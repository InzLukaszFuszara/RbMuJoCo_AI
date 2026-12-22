# frozen_string_literal: true

require_relative 'test_helper'

# Global callbacks, tables and the Ruby views on C memory.
class TestGlobals < MuJoCoTest
  def teardown
    mj.mj_reset_callbacks
    super
  end

  def test_physics_callbacks
    calls = []
    mj.mjcb_passive = ->(_model, data) { (calls << :passive) && data.qfrc_passive[0] = 2.0 }
    mj.mjcb_control = ->(_model, data) { (calls << :control) && data.ctrl[0] = 0.5 }
    mj.mjcb_sensor = ->(_model, _data, _stage) { calls << :sensor }
    mj.mjcb_contactfilter = ->(_model, _data, _first, _second) { 1 }
    mj.mjcb_time = -> { 1.0 }
    data.qpos[2] = 0.05
    mj.mj_step(model, data)

    assert_includes calls, :passive
    assert_in_delta 0.5, data.ctrl[0]
    assert_in_delta 2.0, data.qfrc_passive[0]
    assert_equal(0, data.contact.count { |contact| contact.geom.to_a.include?(id(MJOBJ_GEOM, 'ball')) })
    refute_nil mj.mjcb_control
    mj.mj_reset_callbacks

    assert_nil mj.mjcb_control
  end

  def test_actuator_callbacks
    @spec = parse(SCENE.sub('<motor name="motor" joint="shoulder" gear="2"/>', <<~XML))
      <general name="user" joint="shoulder" dyntype="user" gaintype="user" biastype="user" actdim="1"/>
    XML
    mj.mjcb_act_dyn = ->(_model, _data, _id) { 0.0 }
    mj.mjcb_act_gain = ->(_model, _data, _id) { 3.0 }
    mj.mjcb_act_bias = ->(_model, _data, _id) { 1.5 }
    mj.mj_forward(model, data)

    assert_in_delta 1.5, data.actuator_force[0]
  end

  def test_error_in_callback_reaches_ruby
    mj.mjcb_control = ->(_model, _data) { raise ArgumentError, 'from Ruby' }

    assert_raises(ArgumentError) { mj.mj_step(model, data) }
  end

  def test_string_tables
    assert_equal 'constraint', mj.mjdisablestring[0].downcase
    assert_equal [MJNENABLE, MJNTIMER, MJNLABEL, MJNFRAME],
                 [mj.mjenablestring, mj.mjtimerstring, mj.mjlabelstring, mj.mjframestring].map(&:size)
    assert_equal [MJNVISFLAG, 3], [mj.mjvisstring.size, mj.mjvisstring[0].size]
    assert_equal MJNRNDFLAG, mj.mjrndstring.size
    assert_equal MJNTOPIC, mj.mjtopicstring.size
    assert_equal([MJNGEOMTYPES] * 2, mj.mjcollisionfunc.then { |table| [table.size, table[0].size] })
  end

  def test_memory_handlers
    assert_nil mj.mju_user_malloc
    assert_nil mj.mju_user_free
    assert_nil mj.mju_user_error
  end

  def test_array_view
    view = data.qpos

    assert_equal model.nq, view.size
    assert_in_delta view[model.nq - 1], view[-1]
    assert_raises(IndexError) { view[model.nq] }
    assert_raises(IndexError) { view.replace(zeros(model.nq + 1)) }
    assert_equal [0, 0, 1], data.xpos.row(1).to_a
    assert_raises(IndexError) { data.xpos.row(model.nbody) }
    assert_match(/ArrayView double/, view.inspect)
  end

  def test_data_needs_model
    detached = MjData.new(data.to_ptr)

    assert_raises(ArgumentError) { detached.qpos }
    detached.model = model

    assert_equal data.qpos, detached.qpos
  end

  def test_struct_accessors
    model.opt.gravity = [0, 0, -1.62]

    assert_equal [0, 0, -1.62], model.opt.gravity.to_a
    figure = MjvFigure.new
    assert_raises(ArgumentError) { figure.title = 'x' * 1001 }
    assert_equal model, MjModel.new(model.to_ptr)
  end

  def test_missing_library
    code = "require '#{File.expand_path('../lib/rb_mujoco', __dir__)}'; begin; MuJoCo.mj_version; " \
           'rescue MuJoCo::LibraryError => e; puts e.message; end'
    output = IO.popen({ 'MUJOCO_LIB' => '/missing.so' }, [RbConfig.ruby, '-e', code], &:read)

    assert_match(/set MUJOCO_LIB/, output)
  end
end
