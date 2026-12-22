# frozen_string_literal: true

require 'open3'

# Reads the MuJoCo C headers and describes them as plain Ruby data.
#
# The C preprocessor does the hard part, so only the small subset of C that the
# MuJoCo headers use after preprocessing has to be understood here.
class HeaderParser
  HEADERS = %w[mujoco.h mjbatch.h mjrfilament.h].freeze
  EXTRA_SECTIONS = { 'mjbatch.h' => 'Batched simulation', 'mjrfilament.h' => 'Filament rendering' }.freeze

  # C types that are spelled differently in FFI.
  PRIMITIVES = {
    'mjtNum' => 'double', 'mjtByte' => 'uint8', 'mjtBool' => 'bool', '_Bool' => 'bool', 'mjtSize' => 'int64',
    'unsigned char' => 'uint8', 'unsigned int' => 'uint', 'unsigned' => 'uint', 'uint8_t' => 'uint8',
    'uint16_t' => 'uint16', 'uint32_t' => 'uint32', 'uint64_t' => 'uint64', 'int64_t' => 'int64',
    'int32_t' => 'int32',
    'uintptr_t' => 'uintptr_t', 'size_t' => 'size_t', 'int' => 'int', 'float' => 'float', 'double' => 'double',
    'char' => 'char', 'void' => 'void'
  }.freeze

  Function = Data.define(:name, :result, :params, :section, :comment, :prototype)
  Param = Data.define(:name, :type)
  Field = Data.define(:name, :type, :count, :comment)
  Struct = Data.define(:name, :fields, :union)
  Global = Data.define(:name, :type, :count)

  attr_reader :constants, :enums, :structs, :callbacks, :functions, :globals, :macros, :dimensions

  def initialize(include_dir)
    @include_dir = include_dir
    @constants = {}
    @enums = {}
    @structs = {}
    @callbacks = {}
    @aliases = PRIMITIVES.dup
    parse
  end

  # Ruby class name of a C struct: +mjsBody+ becomes +MjsBody+.
  def self.class_name(name) = name.sub(/\Amj/, 'Mj')

  private

  def parse
    @raw = HEADERS.to_h { |file| [file, File.read(File.join(@include_dir, 'mujoco', file))] }
    @comments = field_comments
    parse_defines
    parse_types(preprocess(HEADERS.map { |file| "#include <mujoco/#{file}>" }.join("\n")))
    link_forward_references
    @functions = @raw.flat_map { |file, text| parse_functions(file, text) }
    @globals = parse_globals
    @macros = @raw['mujoco.h'].scan(/#define (mju_\w+) +(\w+)$/).uniq(&:first).to_h
    @dimensions = { 'MjModel' => array_sizes('MJMODEL_POINTERS'), 'MjData' => array_sizes(data_arrays) }
  end

  # Fields may point at structs that the headers define later on.
  def link_forward_references
    relink = ->(type) { type.sub(/\bmj\w+(?=\*)/) { |name| @structs.key?(name) ? self.class.class_name(name) : name } }
    @structs.transform_values! do |struct|
      struct.with(fields: struct.fields.map { |field| field.with(type: relink.call(field.type)) })
    end
    @callbacks.transform_values! { |result, params| [relink.call(result), params.map(&relink)] }
  end

  def preprocess(source, *flags)
    output, status = Open3.capture2('gcc', '-E', '-P', *flags, '-I', @include_dir, '-x', 'c', '-', stdin_data: source)
    raise 'gcc could not preprocess the MuJoCo headers' unless status.success?

    output
  end

  def parse_defines
    defines = preprocess(HEADERS.map { |file| "#include <mujoco/#{file}>" }.join("\n"), '-dM')
    defines.scan(/^#define (mj[A-Z]\w*) +(\(?-?[\d.][\w.+-]*\)?)$/) do |name, value|
      @constants[name] = Float(value.delete('()'), exception: false)&.then { |f| value.match?(/[.eE]/) ? f : f.to_i }
    end
    @constants.compact!
  end

  def parse_types(source)
    source = source.gsub(/__attribute__\s*\(\(.*?\)\)|_Static_assert\s*\(.*?\);/m, '')
    statements(source).each do |text|
      case text
      when /\Atypedef enum\b[^{]*\{(.*)\}\s*(\w+)\z/m then parse_enum(Regexp.last_match(2), Regexp.last_match(1))
      when /\Aenum\s*\{(.*)\}\z/m then parse_enum('anonymous', Regexp.last_match(1))
      when /\Atypedef (struct|union)\b[^{]*\{(.*)\}\s*(mj\w+)\z/m
        parse_struct(Regexp.last_match(3), Regexp.last_match(2), union: Regexp.last_match(1) == 'union')
      when /\A(?:typedef )?struct (mj\w+)_\s*\{(.*)\}\z/m
        parse_struct(Regexp.last_match(1), Regexp.last_match(2))
      when /\Atypedef ([^{}(]+?)\s*\(\s*\*\s*(mj\w+)\)\s*\((.*)\)\z/m
        @callbacks[Regexp.last_match(2)] = [type(Regexp.last_match(1)), params(Regexp.last_match(3)).map(&:type)]
      when /\Atypedef (\w+) (mj\w+)\z/ then @aliases[Regexp.last_match(2)] = Regexp.last_match(1)
      end
    end
  end

  # Splits C source at the semicolons that are outside of braces.
  def statements(source)
    depth = 0
    source.each_char.with_object([+'']) do |char, list|
      depth += { '{' => 1, '}' => -1 }.fetch(char, 0)
      next list << +'' if char == ';' && depth.zero?

      list.last << char
    end.map(&:strip)
  end

  def parse_enum(name, body)
    value = -1
    @enums[name] = body.split(',').map(&:strip).reject(&:empty?).to_h do |entry|
      key, expression = entry.split('=', 2).map(&:strip)
      value = expression ? evaluate(expression) : value + 1
      @constants[key] = value
      [key, value]
    end
    @aliases[name] = 'int'
  end

  def parse_struct(name, body, union: false)
    fields = statements(body).reject(&:empty?).flat_map { |text| parse_field(name, text) }
    @structs[name] = Struct.new(name: self.class.class_name(name), fields:, union:)
  end

  def parse_field(owner, text)
    case text
    when /\A(struct|union)\b[^{]*\{(.*)\}\s*(\w*)\z/m then parse_nested(owner, *Regexp.last_match.captures)
    when /\A(.+?)\(\s*\*\s*(\w+)\)\s*\((.*)\)\z/m
      _, result, field, arguments = *Regexp.last_match
      callback = "#{owner}_#{field}"
      @callbacks[callback] = [type(result), params(arguments).map(&:type)]
      [field(owner, field, "&#{callback}")]
    else parse_plain_field(owner, text)
    end
  end

  def parse_nested(owner, kind, body, field_name)
    nested = "#{owner}#{field_name.empty? ? 'Union' : field_name.capitalize}"
    own_comments = @comments.select { |(struct, _), _| struct == owner }
    own_comments.each { |(_, name), comment| @comments[[nested, name]] ||= comment }
    parse_struct(nested, body, union: kind == 'union')
    [field(owner, field_name.empty? ? 'union' : field_name, self.class.class_name(nested))]
  end

  def parse_plain_field(owner, text)
    pattern = /\A((?:const )?(?:unsigned )?(?:struct )?\w+(?:\s*\*(?:\s*const\b)?)*)\s*(\w.*?)(,.*)?\z/m
    base, first, rest = text.match(pattern).captures
    [first, *rest.to_s.split(',').map(&:strip).reject(&:empty?)].map do |declarator|
      name, *sizes = declarator.scan(/\w[^\[\]]*/).map(&:strip)
      field(owner, name, type(base), sizes.empty? ? nil : sizes.map { |size| evaluate(size) }.reduce(:*))
    end
  end

  def field(owner, name, type, count = nil)
    Field.new(name:, type:, count:, comment: @comments[[owner, name]])
  end

  def field_comments
    Dir[File.join(@include_dir, 'mujoco', '*.h')].each_with_object({}) do |path, comments|
      owner = nil
      File.foreach(path) do |line|
        owner = Regexp.last_match(1) if line =~ /^(?:typedef )?struct (mj\w+)_ *\{/
        comments[[owner, Regexp.last_match(1)]] ||= Regexp.last_match(2) if line =~ %r{(\w+)(?:\[[^\]]*\])*; *// (.+)}
      end
    end
  end

  # Type notation shared with RbMuJoCo::Type: <tt>const double*3?</tt> is a
  # nullable pointer to at least three read-only doubles.
  def type(text, count: nil, nullable: false)
    text = text.gsub(/\bstruct\b/, '').gsub(/\bconst\b\s*(?=\*|\z)/, '').strip
    const = text.start_with?('const ')
    stars = text.count('*')
    base = resolve(text.delete('*').sub(/\Aconst /, '').strip)
    return base if stars.zero? && count.nil?
    return "&#{base.delete_prefix('&')}" if base.start_with?('&')

    "#{'const ' if const}#{base}#{'*' * [stars, 1].max}#{count}#{'?' if nullable}"
  end

  def resolve(name)
    name = name.chomp('_')
    name = @aliases[name] while @aliases.key?(name) && @aliases[name] != name
    return "&#{name}" if @callbacks.key?(name)

    @structs.key?(name) ? self.class.class_name(name) : name
  end

  def params(text, nullable = [])
    return [] if text.strip == 'void'

    split_params(text).reject { |param| param == '...' }.each_with_index.map do |param, index|
      parse_param(param, index, nullable)
    end
  end

  def parse_param(text, index, nullable)
    if text =~ /\A(.+?)\(\s*\*\s*(\w+)\)\s*\((.*)\)\z/m
      _, result, name, arguments = *Regexp.last_match
      @callbacks[name] = [type(result), params(arguments).map(&:type)]
      return Param.new(name:, type: "&#{name}")
    end
    base, name, size = text.match(/\A(.*?[\s*])(\w+)?\s*(?:\[(\w*)\])?\z/m)&.captures || [text, nil, nil]
    if @aliases.key?(name)
      base = "#{base}#{name}"
      name = nil
    end
    Param.new(name: name || "arg#{index}", type: type(base, count: size, nullable: nullable.include?(name)))
  end

  def split_params(text)
    depth = 0
    text.gsub(/\s+/, ' ').each_char.with_object([+'']) do |char, list|
      depth += { '(' => 1, ')' => -1 }.fetch(char, 0)
      char == ',' && depth.zero? ? list << +'' : list.last << char
    end.map(&:strip)
  end

  def parse_functions(file, text)
    section = EXTRA_SECTIONS[file]
    pattern = %r{^//-+ (?<section>.*?) -+$|(?<comment>(?:^//.*\n)*)^MJ(?:RF)?API (?<prototype>(?!extern)[^;]+);}
    text.to_enum(:scan, pattern).filter_map do
      match = Regexp.last_match
      next (section = match[:section] unless EXTRA_SECTIONS.key?(file)) && nil if match[:section]

      function(section, match[:comment].gsub(%r{^// ?}, '').strip, match[:prototype])
    end
  end

  def function(section, comment, prototype)
    prototype = prototype.sub(/\s*mjPRINTFLIKE.*/m, '').gsub(/\s+/, ' ')
    result, name, arguments = prototype.match(/\A(.*?)\b(mj\w+)\((.*)\)\z/).captures
    nullable = comment[/^Nullable: (.*)/, 1].to_s.scan(/\w+/)
    Function.new(name:, result: type(result), params: params(arguments, nullable), section:, comment:,
                 prototype:)
  end

  def parse_globals
    @raw['mujoco.h'].scan(/^MJAPI extern ([^;]+);/).flatten.map do |text|
      if text =~ /\A(.+?)\(\s*\*\s*(\w+)\)\s*\((.*)\)\z/
        _, result, name, arguments = *Regexp.last_match
        @callbacks[name] = [type(result), params(arguments).map(&:type)]
        next Global.new(name:, type: "&#{name}", count: nil)
      end
      base, name, sizes = text.match(/\A(.*?)\s*\b(mj\w+)((?:\[\w+\])*)\z/).captures
      dimensions = sizes.scan(/\w+/).map { |size| evaluate(size) }
      Global.new(name:, type: type(base), count: dimensions.empty? ? nil : dimensions)
    end
  end

  def data_arrays = macro_names('MJDATA_').join("\n")

  def macro_names(prefix)
    names = File.read(File.join(@include_dir, 'mujoco', 'mjxmacro.h')).scan(/^#define (#{prefix}\w*POINTERS\w*)/)
    names.flatten.uniq
  end

  # Expands the X macros into <tt>field => [rows, columns]</tt>.
  def array_sizes(macros)
    source = <<~C
      #include <mujoco/mujoco.h>
      #include <mujoco/mjxmacro.h>
      #undef MJ_M
      #undef MJ_D
      #define MJ_M(n) n
      #define MJ_D(n) n
      #define X(type, name, nr, nc) @@ name|nr|nc @@
      #define XNV X
      #{macros}
    C
    preprocess(source).scan(/@@ (\w+)\s*\|(.*?)\|(.*?) @@/m).to_h do |name, rows, columns|
      [name, [rows.strip, columns.strip].map { |size| dimension(size) }]
    end
  end

  def dimension(text)
    evaluate(text)
  rescue ArgumentError
    text
  end

  # Evaluates an integer constant expression such as <tt>1<<3</tt>.
  def evaluate(text)
    expression = text.gsub(/\b[a-z]\w*/i) { |name| @constants.fetch(name) { raise ArgumentError, name } }
    raise ArgumentError, text unless expression.match?(/\A[\dxXa-fA-F\s()+*|<>-]+\z/)

    Integer(eval(expression)) # rubocop:disable Security/Eval -- the pattern above allows integer arithmetic only
  end
end
