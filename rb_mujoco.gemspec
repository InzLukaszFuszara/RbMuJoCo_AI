# frozen_string_literal: true

require_relative 'lib/rb_mujoco/version'

Gem::Specification.new do |spec|
  spec.name = 'rb_mujoco'
  spec.version = MuJoCo::VERSION
  spec.authors = ['Łukasz Fuszara']
  spec.summary = 'Ruby bindings for the C API of the MuJoCo physics engine'
  spec.description = <<~TEXT
    All 672 functions of the MuJoCo 4.2.0 C API, with its structs, constants and callbacks, called through FFI under
    their C names. The bindings add no features of their own.

    Install it with "gem install rb_mujoco" and add the MuJoCo 4.2.0 libraries, which are not part of the gem.

    Optional viewer for Ruby on Rails: "bin/rails generate rb_mujoco:install" adds the helper mujoco_viewer, which
    runs a model in the browser with the official WebAssembly build of MuJoCo and draws it with Three.js.

    Tutorials in English and Polish, from the first steps to expert level: https://inzlukaszfuszara.github.io/RbMuJoCo_AI/

    Tested with Ruby 3.1, 3.2, 3.3, 3.4 and 4.0 on Linux (Ubuntu 24.04, x86_64 and ARM64), macOS 15 (ARM64), Windows
    (x86_64) and Wine (x86_64). The Filament renderer is tested only on Linux. MuJoCo has no ready libraries for
    32-bit systems, Macs with Intel processors and Windows on ARM64.
  TEXT
  spec.homepage = 'https://github.com/InzLukaszFuszara/RbMuJoCo_AI'
  spec.metadata = {
    'bug_tracker_uri' => "#{spec.homepage}/issues",
    'changelog_uri' => "#{spec.homepage}/blob/main/CHANGELOG.md",
    'documentation_uri' => 'https://inzlukaszfuszara.github.io/RbMuJoCo_AI/',
    'source_code_uri' => "#{spec.homepage}/tree/main",
    'rubygems_mfa_required' => 'true'
  }
  # Code, documentation, MuJoCo for the browser with the descriptions from its headers, and Three.js.
  spec.licenses = %w[GPL-3.0-only CC-BY-SA-4.0 Apache-2.0 MIT]
  spec.required_ruby_version = '>= 3.1'
  spec.files = Dir['lib/**/*', 'examples/**/*', '*.md', 'LICENSE*', 'LICENSES/*'].select { |path| File.file?(path) }
  spec.add_dependency 'ffi', '~> 1.17'
end
