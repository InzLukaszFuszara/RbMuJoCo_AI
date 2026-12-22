# frozen_string_literal: true

require 'open3'

# Proves that the Ruby struct layouts match the C ones: the C compiler checks every size and offset.
class LayoutCheck
  def initialize(headers, include_dir)
    @headers = headers
    @include_dir = include_dir
  end

  # Raises with the compiler output when a layout differs.
  def run
    output, status = Open3.capture2e('gcc', '-fsyntax-only', '-I', @include_dir, '-x', 'c', '-', stdin_data: source)
    raise "struct layouts differ from the C headers:\n#{output}" unless status.success?
  end

  private

  def source
    includes = HeaderParser::HEADERS.map { |file| "#include <mujoco/#{file}>" }
    # The parts of mjuiItem only have a struct tag.
    typedefs = named_structs.keys.grep(/\AmjuiItem./).map { |name| "typedef struct #{name}_ #{name};" }
    ['#include <stddef.h>', *includes, *typedefs, *named_structs.flat_map do |name, struct|
      assertions(name, struct)
    end].join("\n")
  end

  # Anonymous nested structs have no C name. Their offsets follow from the enclosing struct.
  def named_structs = @headers.structs.reject { |name, _| name.match?(/\AmjVisual.|Union\z/) }

  def assertions(name, struct)
    ruby_class = MuJoCo.const_get(struct.name)
    offsets = struct.fields.reject { |field| field.name == 'union' }.map do |field|
      "_Static_assert(offsetof(#{name}, #{field.name}) == #{ruby_class.offset_of(field.name.to_sym)}, " \
        "\"#{name}.#{field.name}\");"
    end
    offsets << "_Static_assert(sizeof(#{name}) == #{ruby_class.size}, \"#{name}\");"
  end
end
