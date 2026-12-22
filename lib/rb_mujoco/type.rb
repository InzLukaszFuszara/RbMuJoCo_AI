# frozen_string_literal: true

module MuJoCo
  # A C type written in the short notation of the generated files.
  #
  # <tt>const double*3?</tt> reads: a nullable pointer to three read-only doubles.
  # <tt>&mjfGeneric</tt> is a function pointer with the signature CALLBACKS[:mjfGeneric].
  class Type
    PATTERN = /\A(?<const>const )?(?<base>&?\w+)(?<stars>\**)(?<count>\d+)?(?<nullable>\?)?\z/

    # Reading and writing of the numbers behind a pointer.
    NUMBERS = {
      'double' => :double, 'float' => :float, 'int' => :int32, 'int32' => :int32, 'uint' => :uint32,
      'int64' => :int64, 'uint64' => :uint64, 'size_t' => :uint64, 'uintptr_t' => :uint64, 'uint8' => :uint8,
      'uint16' => :uint16, 'bool' => :uint8, 'char' => :int8
    }.freeze

    @cache = {}

    # Returns the Type for +text+, which is parsed only once.
    def self.[](text) = @cache[text] ||= new(text)

    attr_reader :base, :count

    def initialize(text)
      match = PATTERN.match(text) or raise ArgumentError, "unknown type: #{text}"
      @const = !match[:const].nil?
      @base = match[:base].delete_prefix('&')
      @callback = match[:base].start_with?('&')
      @depth = match[:stars].size
      @count = match[:count]&.to_i
      @nullable = !match[:nullable].nil?
      freeze
    end

    def const? = @const
    def callback? = @callback
    def nullable? = @nullable
    def pointer? = @depth.positive?
    def struct? = @depth < 2 && base.start_with?('Mj')
    def string? = @depth == 1 && base == 'char'
    def number? = NUMBERS.key?(base) && @depth < 2
    def bytes? = @depth == 1 && base == 'void'

    # The Struct subclass behind this type.
    def struct_class = MuJoCo.const_get(base)

    # The matching FFI type for a parameter, a result or a struct field.
    def ffi
      return :pointer if pointer? || callback?
      return struct_class.by_value if struct?

      { 'uintptr_t' => :uint64 }.fetch(base, base).to_sym
    end

    # FFI name of the number behind the pointer, such as +:double+.
    def number = NUMBERS.fetch(base)
  end
end
