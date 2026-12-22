# frozen_string_literal: true

require_relative 'lib/rb_mujoco/version'

Gem::Specification.new do |spec|
  spec.name = 'rb_mujoco'
  spec.version = MuJoCo::VERSION
  spec.authors = ['Łukasz Fuszara']
  spec.summary = 'Ruby bindings for the MuJoCo C API'
  spec.description = 'Every function, struct and constant of the MuJoCo 4.2.0 C API, called through FFI.'
  spec.homepage = 'https://github.com/InzLukaszFuszara/RbMuJoCo_AI'
  spec.license = 'Apache-2.0'
  spec.required_ruby_version = '>= 3.2'
  spec.metadata['rubygems_mfa_required'] = 'true'
  spec.files = Dir['lib/**/*.rb', 'examples/**/*', 'README.md', 'ROADMAP.md', 'LICENSE']
  spec.add_dependency 'ffi', '~> 1.17'
end
