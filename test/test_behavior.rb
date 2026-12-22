# frozen_string_literal: true

require_relative 'test_helper'

# Whole simulations compared with the laws of physics, and data that travels between Ruby and C.
class TestBehavior < MuJoCoTest
  GRAVITY = 9.81

  PENDULUM = <<~XML
    <mujoco>
      <option timestep="0.001" integrator="RK4"><flag energy="enable"/></option>
      <worldbody>
        <body>
          <joint name="hinge" axis="0 1 0"/>
          <geom type="capsule" fromto="0 0 0 .5 0 0" size=".02" mass="1"/>
        </body>
      </worldbody>
    </mujoco>
  XML

  BALL = <<~XML
    <mujoco>
      <worldbody>
        <geom type="plane" size="1 1 .1"/>
        <body pos="0 0 .1"><freejoint/><geom size=".1" mass="2"/></body>
      </worldbody>
    </mujoco>
  XML

  # A horizontal slider, so gravity does not disturb it.
  SLIDER = <<~XML
    <mujoco>
      <worldbody>
        <body>
          <joint name="slide" type="slide" axis="1 0 0" damping="20"/>
          <geom size=".1" mass="1"/>
        </body>
      </worldbody>
      <actuator><position joint="slide" kp="100"/></actuator>
    </mujoco>
  XML

  def simulate(steps, target = data)
    steps.times { mj.mj_step(model, target) }
  end

  def test_free_fall
    @spec = parse(BALL.sub('0 0 .1"><freejoint', '0 0 10"><freejoint'))
    simulate(100)
    step = model.opt.timestep

    assert_in_delta(-GRAVITY * 100 * step, data.qvel[2], 1e-9)
    # Semi-implicit Euler moves with the new velocity: 1 + 2 + ... + 100 steps.
    assert_in_delta 10 - (GRAVITY * (step**2) * 5050), data.qpos[2], 1e-9
  end

  def test_pendulum_keeps_its_energy
    @spec = parse(PENDULUM)
    before = data.energy.sum
    simulate(300)

    assert_operator data.energy[1], :>, 0.1, 'the pendulum should be moving'
    assert_in_delta before, data.energy.sum, 1e-6
  end

  def test_floor_carries_the_weight_of_a_resting_ball
    @spec = parse(BALL)
    simulate(2000)
    mj.mj_forward(model, data)
    mj.mj_contact_force(model, data, 0, force = zeros(6))

    assert_equal 1, data.ncon
    assert_in_delta 2 * GRAVITY, force[0], 1e-3
    assert_in_delta 0, data.qvel[2], 1e-6
  end

  def test_joint_limit_stops_the_motion
    @spec = parse(PENDULUM.sub('axis="0 1 0"', 'axis="0 1 0" range="-30 30" damping=".5"'))
    simulate(5000)

    # Without the limit the pendulum would hang at 90 degrees.
    assert_in_delta 30, data.qpos[0] * 180 / Math::PI, 1
    assert_equal 1, data.nefc
  end

  def test_position_actuator_reaches_its_target
    @spec = parse(SLIDER)
    data.ctrl[0] = 0.3
    simulate(2000)

    assert_in_delta 0.3, data.qpos[0], 1e-4
    assert_in_delta 0, data.actuator_force[0], 1e-2
  end

  def test_jacobian_matches_finite_differences
    site = id(MJOBJ_SITE, 'tip')
    joint = model.jnt_dofadr[id(MJOBJ_JOINT, 'shoulder')]
    mj.mj_jac_site(model, data, jacobian = zeros(3 * model.nv), nil, site)
    before = data.site_xpos.row(site).to_a
    move = zeros(model.nv).tap { |velocity| velocity[joint] = 1.0 }
    mj.mj_integrate_pos(model, data.qpos, move, 1e-6)
    mj.mj_kinematics(model, data)
    slope = data.site_xpos.row(site).zip(before).map { |after, start| (after - start) / 1e-6 }

    assert_close jacobian.each_slice(model.nv).map { |row| row[joint] }, slope, 1e-5
  end

  def test_restored_state_repeats_the_simulation
    simulate(20)
    state = zeros(mj.mj_state_size(model, MJSTATE_INTEGRATION))
    mj.mj_get_state(model, data, state, MJSTATE_INTEGRATION)
    simulate(50)
    first = data.qpos.to_a
    mj.mj_set_state(model, data, state, MJSTATE_INTEGRATION)
    simulate(50)

    assert_equal first, data.qpos.to_a
  end

  def test_binary_model_gives_the_same_simulation
    in_tmpdir do |dir|
      mj.mj_save_model(model, "#{dir}/scene.mjb", nil, 0)
      loaded = mj.mj_load_model("#{dir}/scene.mjb", nil)
      other = mj.mj_make_data(loaded)
      20.times { mj.mj_step(loaded, other) }
      simulate(20)

      assert_equal data.qpos.to_a, other.qpos.to_a
      mj.mj_delete_data(other)
      mj.mj_delete_model(loaded)
    end
  end

  def test_polish_names_survive_the_way_through_c
    @spec = parse(SCENE.gsub('"shoulder"', '"ramię"'))
    joint = id(MJOBJ_JOINT, 'ramię')

    assert_operator joint, :>=, 0
    assert_equal 'ramię', mj.mj_id2name(model, MJOBJ_JOINT, joint)
  end

  def test_frozen_error_text_is_rejected_before_the_call
    text = 'unchanged'

    assert_raises(FrozenError) { mj.mj_parse_xml_string('<foo/>', nil, text, 200) }
    assert_equal 'unchanged', text
  end
end
