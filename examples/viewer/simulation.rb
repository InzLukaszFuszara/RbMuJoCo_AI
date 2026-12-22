# frozen_string_literal: true

require 'rb_mujoco'

# Model, state and camera shown by the viewer.
class Simulation
  attr_reader :model, :data, :camera, :scene

  def initialize(path)
    error = +''
    @model = MuJoCo.mj_load_xml(path, nil, error, 1000) or abort error
    @data = MuJoCo.mj_make_data(model)
    @option = MuJoCo::MjvOption.new.tap { |option| MuJoCo.mjv_default_option(option) }
    @camera = MuJoCo::MjvCamera.new.tap { |camera| MuJoCo.mjv_default_free_camera(model, camera) }
    @scene = MuJoCo::MjvScene.new.tap { |scene| MuJoCo.mjv_default_scene(scene) }
    MuJoCo.mjv_make_scene(model, scene, 1000)
    MuJoCo.mj_forward(model, data)
  end

  # Steps the physics for +seconds+ of simulated time.
  def advance(seconds)
    finish = data.time + seconds
    MuJoCo.mj_step(model, data) while data.time < finish
  end

  def reset
    MuJoCo.mj_reset_data(model, data)
    MuJoCo.mj_forward(model, data)
  end

  def move_camera(action, horizontal, vertical)
    MuJoCo.mjv_move_camera(model, action, horizontal, vertical, camera)
  end

  # The abstract scene for the current state.
  def updated_scene
    MuJoCo.mjv_update_scene(model, data, @option, nil, camera, MuJoCo::MJCAT_ALL, scene)
    scene
  end
end
