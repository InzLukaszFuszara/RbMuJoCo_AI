# frozen_string_literal: true

module MuJoCo
  # Converts Ruby arguments to C and copies the results back.
  module Arguments
    # C crashes on a NULL here, apart from the functions that allocate a missing destination.
    REQUIRED = %w[MjModel MjData MjSpec mjBatch].freeze
    ALLOCATES = %i[mj_copyModel mj_copyData mjv_copyData].freeze

    module_function

    # The C value of argument +index+.
    def convert(signature, args, index)
      type = signature.params[index]
      value = args[index]
      return value unless type.pointer? || type.callback? || type.struct?

      validate(signature, index, value)
      return value if type.struct? && !type.pointer?
      return text_buffer(args, index) if type.string? && !type.const? && value.is_a?(String)

      pointer(type, value)
    end

    # Memory address for +value+, which may be a Proc, String, Array, struct or pointer.
    def pointer(type, value)
      case value
      when nil then FFI::Pointer::NULL
      when Proc, Method then Callback.function(type, value)
      when String then FFI::MemoryPointer.new(:char, value.bytesize + 1).put_bytes(0, value)
      when Array then array_pointer(type, value.flatten)
      else value.to_ptr
      end
    end

    # C writes to copies of arrays and strings, so these are updated after the call.
    def copy_back(signature, args, converted)
      signature.params.zip(args, converted) do |type, value, memory|
        next if type.const? || !type.pointer?

        case value
        when Array then value.replace(ArrayView.new(memory, type, value.flatten.size).to_a)
        when String then value.replace(type.string? ? Native.text(memory) : memory.read_bytes(value.bytesize))
        end
      end
    end

    def validate(signature, index, value)
      type = signature.params[index]
      problem = value.nil? ? nil_problem(signature, index) : value_problem(type, value)
      raise problem.first, "argument #{index + 1} of #{signature.name} #{problem.last}" if problem
    end

    def nil_problem(signature, index)
      type = signature.params[index]
      return if type.nullable? || (index.zero? && ALLOCATES.include?(signature.name))

      [ArgumentError, 'cannot be nil'] if REQUIRED.include?(type.base)
    end

    def value_problem(type, value)
      return if value.is_a?(FFI::Pointer)
      return struct_problem(type, value) if type.struct?
      return unless type.count && value.respond_to?(:size)

      size = [*value].flatten.size
      [ArgumentError, "needs #{type.count} elements, not #{size}"] if size < type.count
    end

    def struct_problem(type, value)
      return if value.is_a?(type.struct_class) || (value.is_a?(Array) && type.pointer?)

      [TypeError, "has to be a #{type.struct_class}, not #{value.class}"]
    end

    # Output text needs as many bytes as the size argument that follows it promises.
    def text_buffer(args, index)
      text = args[index]
      raise FrozenError, "can't modify frozen String: #{text.inspect}" if text.frozen?

      size = args.drop(index + 1).find { |value| value.is_a?(Integer) } || 0
      FFI::MemoryPointer.new(:char, [size, text.bytesize].max + 1).put_string(0, text)
    end

    def array_pointer(type, values)
      element = type.struct? ? type.struct_class : type.number
      FFI::MemoryPointer.new(element, [values.size, 1].max).tap do |memory|
        ArrayView.new(memory, type, values.size).replace(values)
      end
    end
  end
end
