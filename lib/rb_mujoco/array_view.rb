# frozen_string_literal: true

module MuJoCo
  # A window on an array that lives in C memory. Nothing is copied until it is read.
  #
  #   data.qpos[2] = 1.5
  #   data.qpos.to_a # => [0.0, 0.0, 1.5]
  #   data.xpos.row(1) # => position of body 1
  #
  # The view is valid as long as the C object that owns the memory.
  class ArrayView
    include Enumerable

    attr_reader :columns, :size

    # +owner+ is kept alive together with the view.
    def initialize(pointer, type, size, columns: 1, owner: nil)
      @pointer = pointer
      @type = type
      @columns = columns
      @size = pointer.null? ? 0 : size
      @owner = owner
      @element_size = type.struct? ? type.struct_class.size : FFI.type_size(type.number)
    end

    def [](index)
      address = @pointer + (check(index) * @element_size)
      return type.struct_class.new(address).tap { |struct| struct.owner = @owner } if type.struct?

      from_c(address.public_send(:"get_#{type.number}", 0))
    end

    def []=(index, value)
      address = @pointer + (check(index) * @element_size)
      if type.struct?
        address.put_bytes(0, value.to_ptr.read_bytes(@element_size))
      else
        address.public_send(:"put_#{type.number}", 0, to_c(value))
      end
    end

    def each
      return enum_for { size } unless block_given?

      size.times { |index| yield self[index] }
      self
    end

    def to_a
      return super if type.struct?
      return [] if size.zero?

      @pointer.public_send(:"get_array_of_#{type.number}", 0, size).map { |value| from_c(value) }
    end

    # Overwrites the beginning of the array with +values+.
    def replace(values)
      values = values.to_a.flatten
      raise IndexError, "#{values.size} values do not fit in #{size}" if values.size > size
      return self if values.empty?
      return tap { values.each_with_index { |value, index| self[index] = value } } if type.struct?

      @pointer.public_send(:"put_array_of_#{type.number}", 0, values.map { |value| to_c(value) })
      self
    end

    # Row +index+ of a matrix, as a view.
    def row(index)
      rows = columns.zero? ? 0 : size / columns
      raise IndexError, "row #{index} outside of 0...#{rows}" unless (0...rows).cover?(index)

      self.class.new(@pointer + (index * columns * @element_size), type, columns, owner: @owner)
    end

    def ==(other) = other.respond_to?(:to_a) && to_a == other.to_a
    def to_ptr = @pointer
    def inspect = "#<#{self.class} #{type.base}[#{size}] #{first(8).inspect}>"

    private

    attr_reader :type

    def check(index)
      position = index.negative? ? index + size : index
      return position if (0...size).cover?(position)

      raise IndexError, "index #{index} outside of array of #{size}"
    end

    def from_c(value) = type.base == 'bool' ? !value.zero? : value

    def to_c(value)
      return value unless [true, false].include?(value)

      value ? 1 : 0
    end
  end
end
