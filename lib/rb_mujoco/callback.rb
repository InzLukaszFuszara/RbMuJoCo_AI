# frozen_string_literal: true

module MuJoCo
  # Lets C call Ruby blocks.
  module Callback
    @installed = {}

    module_function

    # A C function pointer that calls +block+ with the signature of +type+.
    def function(type, block)
      result, params = CALLBACKS.fetch(type.base.to_sym)
      result = Type[result]
      params = params.map { |param| Type[param] }
      FFI::Function.new(result.ffi, params.map(&:ffi)) do |*args|
        values = params.zip(args).map { |param, arg| Native.wrap(param, arg) }
        Native.link_model(values)
        value = block.call(*values)
        result.pointer? ? Arguments.pointer(result, value) : value
      end
    end

    # Stores +block+ in a global variable of MuJoCo and keeps it alive there.
    def install(name, type, block)
      @installed[name] = Arguments.pointer(type, block)
      Native.symbol(name).write_pointer(@installed[name])
    end
  end
end
