# frozen_string_literal: true

require 'ffi'

# Ruby bindings for the MuJoCo C API.
#
# Every C function is a module method. Its name keeps the C prefix and continues in snake_case,
# so +mj_loadXML+ is MuJoCo.mj_load_xml. Constants are upcased: +mjGEOM_BOX+ is MuJoCo::MJGEOM_BOX.
module MuJoCo
end

require_relative 'rb_mujoco/version'
require_relative 'rb_mujoco/library'
require_relative 'rb_mujoco/type'
require_relative 'rb_mujoco/array_view'
require_relative 'rb_mujoco/generated/constants'
require_relative 'rb_mujoco/generated/callbacks'
require_relative 'rb_mujoco/struct'
require_relative 'rb_mujoco/arguments'
require_relative 'rb_mujoco/callback'
require_relative 'rb_mujoco/native'
require_relative 'rb_mujoco/generated/structs'
require_relative 'rb_mujoco/generated/functions'
require_relative 'rb_mujoco/generated/globals'
