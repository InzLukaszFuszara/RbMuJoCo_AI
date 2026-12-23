# frozen_string_literal: true

require 'rack'

module MuJoCo
  module Viewer
    # Rack application with the files of the viewer: its script and MuJoCo compiled to WebAssembly.
    #
    # The version is a part of every address, so browsers can keep the files forever:
    #
    #   mount MuJoCo::Viewer::Assets, at: '/rb_mujoco', as: 'rb_mujoco'
    module Assets
      # Directory with the files.
      ROOT = File.expand_path('public', __dir__)
      # First part of every address.
      PREFIX = "/#{VERSION}/".freeze

      FILES = Rack::Deflater.new(Rack::Files.new(ROOT, 'cache-control' => 'public, max-age=31536000, immutable'))
      private_constant :FILES

      module_function

      def call(env)
        path = env['PATH_INFO']
        return [404, { 'content-type' => 'text/plain' }, ['Not Found']] unless path.start_with?(PREFIX)

        FILES.call(env.merge('PATH_INFO' => path.delete_prefix(PREFIX).prepend('/')))
      end
    end
  end
end
