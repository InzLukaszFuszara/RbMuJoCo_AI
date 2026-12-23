# frozen_string_literal: true

require 'rails/generators/base'

module RbMujoco
  module Generators
    # Adds the MuJoCo viewer to a Rails application: <tt>bin/rails generate rb_mujoco:install</tt>.
    # <tt>bin/rails destroy rb_mujoco:install</tt> removes it.
    class InstallGenerator < ::Rails::Generators::Base
      desc 'Adds the mujoco_viewer helper and the address of its files'

      def create_initializer
        create_file 'config/initializers/rb_mujoco.rb', <<~RUBY
          # The helper mujoco_viewer, which runs MuJoCo models in the browser.
          require "rb_mujoco/rails"
        RUBY
      end

      def add_route
        route 'mount MuJoCo::Viewer::Assets, at: "/rb_mujoco", as: "rb_mujoco"'
      end
    end
  end
end
