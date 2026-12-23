# frozen_string_literal: true

require 'active_support/lazy_load_hooks'
require_relative 'version'
require_relative 'rails/assets'
require_relative 'rails/helper'

# Optional integration with Ruby on Rails, which <tt>require 'rb_mujoco'</tt> does not load.
# <tt>bin/rails generate rb_mujoco:install</tt> turns it on in an application.
ActiveSupport.on_load(:action_view) { include MuJoCo::Viewer::Helper }
