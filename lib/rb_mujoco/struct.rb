# frozen_string_literal: true

module MuJoCo
  # Turns field descriptions into an FFI layout and accessors. Fields keep their C names.
  module Fields
    # FFI::Struct relies on these methods, such fields are read with <tt>struct[:name]</tt>.
    RESERVED = %i[pointer layout to_ptr class method object_id hash null? owner model].freeze

    # Data would fit better, but Ruby 3.1 does not have it.
    Field = ::Struct.new(:type, :count, :size, keyword_init: true) # rubocop:disable Lint/StructNewOverride

    def fields = @fields ||= {}

    # Describes one field. +size+ holds rows and columns of an mjModel or mjData array.
    def field(name, type, count = nil, size: nil)
      fields[name] = Field.new(type: Type[type], count:, size:)
    end

    # Fixes the layout once every field is known.
    def build
      layout(*fields.flat_map { |name, field| [name, field.count ? [field.type.ffi, field.count] : field.type.ffi] })
      (fields.keys - RESERVED).each do |name|
        define_method(name) { read_field(name) }
        define_method(:"#{name}=") { |value| write_field(name, value) }
      end
    end
  end

  # Behaviour shared by structs and unions.
  module Accessors
    # Object that owns the memory of this struct.
    attr_accessor :owner

    # The MjModel that gives the array sizes of an MjData.
    attr_accessor :model

    def ==(other) = other.is_a?(self.class) && to_ptr == other.to_ptr
    alias eql? ==
    def hash = to_ptr.address.hash

    def inspect = "#<#{self.class} 0x#{to_ptr.address.to_s(16)}>"

    private

    def read_field(name)
      field = self.class.fields.fetch(name)
      type = field.type
      return inline_array(name, field) if field.count
      return self[name].tap { |struct| struct.owner = self } if type.struct? && !type.pointer?
      return self[name] unless type.pointer?

      read_pointer(self[name], field)
    end

    def inline_array(name, field)
      address = to_ptr + self.class.offset_of(name)
      return address.read_bytes(field.count).unpack1('Z*').force_encoding(Encoding::UTF_8) if text?(field)
      return self[name].to_a if field.type.pointer?

      ArrayView.new(address, field.type, field.count, owner: self)
    end

    def read_pointer(pointer, field)
      type = field.type
      return sized_view(pointer, field) if field.size
      return if pointer.null?
      return type.struct_class.new(pointer) if type.struct?
      return Native.text(pointer) if type.string? && type.const?

      pointer
    end

    def sized_view(pointer, field)
      rows, columns = field.size.map { |size| dimension(size) }
      ArrayView.new(pointer, field.type, rows * columns, columns:, owner: self)
    end

    # Sizes are numbers, names of fields such as +nq+ or products such as +nmocap*3+.
    def dimension(size)
      return size if size.is_a?(Integer)

      size.split('*').map { |part| part.match?(/\A\d+\z/) ? part.to_i : size_field(part.to_sym) }.reduce(:*)
    end

    def size_field(name)
      return self[name] if self.class.fields.key?(name)
      raise ArgumentError, "#{self.class}#model has to be set to read this array" unless model

      model[name]
    end

    def write_field(name, value)
      field = self.class.fields.fetch(name)
      return write_inline(name, field, value) if field.count
      return read_field(name).replace(value) if field.size
      return write_struct(name, value) if field.type.struct? && !field.type.pointer?

      pointer = field.type.pointer? || field.type.callback?
      self[name] = pointer ? retain(name, Arguments.pointer(field.type, value)) : value
    end

    def write_inline(name, field, value)
      return write_text(name, field, value) if text?(field)
      return value.each_with_index { |item, index| self[name][index] = item } if field.type.pointer?

      read_field(name).replace(value)
    end

    def write_text(name, field, value)
      raise ArgumentError, "#{name} holds at most #{field.count - 1} bytes" if value.bytesize >= field.count

      (to_ptr + self.class.offset_of(name)).put_string(0, value)
    end

    def write_struct(name, value)
      (to_ptr + self.class.offset_of(name)).put_bytes(0, value.to_ptr.read_bytes(value.class.size))
    end

    # C keeps only the address, so the memory behind it has to outlive this call.
    def retain(name, pointer)
      (@retained ||= {})[name] = pointer
    end

    def text?(field) = field.type.base == 'char' && !field.type.pointer?
  end

  # Base class of the MuJoCo structs.
  class Struct < FFI::Struct
    extend Fields
    include Accessors
  end

  # Base class of the MuJoCo unions.
  class Union < FFI::Union
    extend Fields
    include Accessors
  end
end
