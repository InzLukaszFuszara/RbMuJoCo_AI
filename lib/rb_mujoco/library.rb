# frozen_string_literal: true

module MuJoCo
  # Raised when a MuJoCo shared library is missing.
  class LibraryError < LoadError; end

  # Finds and opens the shared libraries. Each one is opened when it is first needed.
  module Library
    # Environment variable and default names of every library.
    SOURCES = {
      mujoco: ['MUJOCO_LIB', %w[mujoco libmujoco.so.4.2.0 libmujoco.4.2.0.dylib]],
      filament: ['MUJOCO_FILAMENT_LIB', %w[mujoco_filament]],
      math: [nil, FFI::Platform.windows? ? %w[msvcrt] : %w[libm.so.6 m]]
    }.freeze

    @opened = {}

    module_function

    def open(name) = @opened[name] ||= load(name)

    def load(name)
      variable, defaults = SOURCES.fetch(name)
      names = [variable && ENV.fetch(variable, nil)].compact
      names = defaults if names.empty?
      # Filament resolves its symbols in libmujoco.
      self.open(:mujoco) if name == :filament
      FFI::DynamicLibrary.open(find(names), FFI::DynamicLibrary::RTLD_LAZY | FFI::DynamicLibrary::RTLD_GLOBAL)
    rescue LoadError => e
      raise LibraryError, "cannot open #{names.join(' or ')}, set #{variable} to its path (#{e.message})"
    end

    # First of +names+ that the system linker accepts.
    def find(names)
      paths = names.map { |name| name.include?('/') ? name : FFI.map_library_name(name) }
      paths.find { |path| loadable?(path) } || paths.first
    end

    def loadable?(path)
      FFI::DynamicLibrary.open(path, FFI::DynamicLibrary::RTLD_LAZY | FFI::DynamicLibrary::RTLD_GLOBAL)
    rescue LoadError
      false
    end
  end
end
