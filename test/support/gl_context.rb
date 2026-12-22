# frozen_string_literal: true

# Software OpenGL context for the tests of the classic renderer.
module GLContext
  extend FFI::Library

  RGBA = 0x1908
  UNSIGNED_BYTE = 0x1401

  # Makes a context current, or returns nil when OSMesa is not installed.
  def self.make_current(width, height)
    return @pixels if @pixels

    ffi_lib 'libOSMesa.so.8'
    attach_function :OSMesaCreateContextExt, %i[int int int int pointer], :pointer
    attach_function :OSMesaMakeCurrent, %i[pointer pointer int int int], :bool
    pixels = FFI::MemoryPointer.new(:uint8, width * height * 4)
    context = OSMesaCreateContextExt(RGBA, 24, 8, 8, nil)
    @pixels = pixels if OSMesaMakeCurrent(context, pixels, UNSIGNED_BYTE, width, height)
  rescue LoadError
    nil
  end
end
