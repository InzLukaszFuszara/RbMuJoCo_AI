# frozen_string_literal: true

require_relative 'lib/rb_mujoco/version'

Gem::Specification.new do |spec|
  spec.name = 'rb_mujoco'
  spec.version = MuJoCo::VERSION
  spec.authors = ['Łukasz Fuszara']
  spec.summary = 'Ruby bindings for the MuJoCo C API'
  spec.description = 'Every function, struct and constant of the MuJoCo 4.2.0 C API, called through FFI.'
  spec.homepage = 'https://github.com/InzLukaszFuszara/RbMuJoCo_AI'
  # Code, documentation and the descriptions taken from the MuJoCo headers.
  spec.licenses = %w[GPL-3.0-only CC-BY-SA-4.0 Apache-2.0]
  spec.required_ruby_version = '>= 3.2'
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files = Dir['lib/**/*.rb', 'examples/**/*', '*.md', 'LICENSE*', 'LICENSES/*'].select { |path| File.file?(path) }
  spec.add_dependency 'ffi', '~> 1.17'
end
