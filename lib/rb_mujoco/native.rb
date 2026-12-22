# frozen_string_literal: true

module MuJoCo
  # Calls the C functions described in the generated files.
  #
  # Numeric pointers accept an Array, an ArrayView or an FFI pointer. C writes the results into
  # a copy of the Array, and the Array is updated after the call. An Array therefore needs as
  # many elements as the C function reads or writes.
  module Native
    Signature = ::Struct.new(:name, :result, :params, :symbol, :variadic, keyword_init: true)

    # These functions keep the pointers they receive, so their arguments are never collected.
    KEEPS_ARGUMENTS = /\Amjp_register|\Amju_setLogHandler|\Amjs_setUserValueWithCleanup/

    @signatures = {}
    @functions = {}
    @kept = []

    class << self
      attr_reader :signatures

      # Describes a C function. It is looked up in the library on the first call.
      def bind(name, result, params, symbol: name)
        types = (params - ['...']).map { |type| Type[type] }
        signatures[name] = Signature.new(name:, result: Type[result], params: types, symbol:,
                                         variadic: params.include?('...'))
      end

      def call(name, *args)
        signature = signatures.fetch(name)
        return call_variadic(signature, args) if signature.variadic

        converted = args.each_index.map { |index| Arguments.convert(signature, args, index) }
        @kept << [args, converted] if KEEPS_ARGUMENTS.match?(name)
        result = function(signature).call(*converted)
        Arguments.copy_back(signature, args, converted)
        wrap(signature.result, result, args)
      end

      # Defines the methods that read and, for callbacks, write a C global variable.
      def global(name, type, dimensions = nil)
        type = Type[type]
        reader = name.downcase
        MuJoCo.define_singleton_method(reader) { Native.read_global(name, type, dimensions) }
        return if dimensions

        MuJoCo.define_singleton_method(:"#{reader}=") { |block| Callback.install(name, type, block) }
      end

      # The address held by a callback variable, or a table nested like in C.
      def read_global(name, type, dimensions)
        return present(symbol(name).read_pointer) unless dimensions

        addresses = symbol(name).read_array_of_pointer(dimensions.reduce(:*)).map { |address| present(address) }
        values = type.string? ? addresses.map { |address| address && text(address) } : addresses
        dimensions.drop(1).reverse.reduce(values) { |list, size| list.each_slice(size).to_a }
      end

      # Ruby object for a C result: text, struct or raw pointer, and +nil+ for NULL.
      def wrap(type, result, args = [])
        return result unless type.pointer?
        return if result.null?
        return text(result) if type.string? && type.const?
        return result unless type.struct?

        type.struct_class.new(result).tap { |struct| link_model([*args, struct]) if struct.is_a?(MjData) }
      end

      # MjData does not store the sizes of its arrays, so it remembers its MjModel.
      def link_model(values)
        model = values.find { |value| value.is_a?(MjModel) }
        values.grep(MjData).each { |data| data.model ||= model } if model
      end

      def text(address) = address.read_string.force_encoding(Encoding::UTF_8)

      # Address of a global variable.
      def symbol(name)
        Library.open(:mujoco).find_variable(name.to_s) or raise NotImplementedError, "#{name} is missing"
      end

      private

      def function(signature)
        @functions[signature.name] ||= FFI::Function.new(signature.result.ffi, signature.params.map(&:ffi),
                                                         address(signature), blocking: blocking?(signature))
      end

      def address(signature)
        library_for(signature).find_function(signature.symbol.to_s) or
          raise NotImplementedError, "#{signature.symbol} is missing in the MuJoCo library"
      end

      def library_for(signature)
        return Library.open(:math) if signature.symbol != signature.name

        Library.open(signature.name.start_with?('mjrf_') ? :filament : :mujoco)
      end

      # Worker threads of MuJoCo may call Ruby callbacks, which requires a released interpreter lock.
      def blocking?(signature)
        signature.params.any? { |type| type.pointer? && !type.const? && %w[MjData mjBatch].include?(type.base) }
      end

      # Ruby formats the message, so C receives a single text.
      def call_variadic(signature, args)
        fixed = args.take(signature.params.size - 1)
        message = format(*args.drop(fixed.size))
        types = [*signature.params[..-2].map(&:ffi), :string, :varargs].map { |type| FFI.find_type(type) }
        @functions[signature.name] ||=
          FFI::VariadicInvoker.new(address(signature), types, FFI.find_type(:void), {})
        @functions[signature.name].call(*fixed, '%s', :string, message)
      end

      def present(address) = address.null? ? nil : address
    end
  end
end
