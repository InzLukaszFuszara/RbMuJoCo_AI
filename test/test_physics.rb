# frozen_string_literal: true

require_relative 'test_helper'

# Pipeline components, support functions, ray casting, derivatives and printing.
class TestPhysics < MuJoCoTest
  PIPELINE = %i[
    mj_fwd_kinematics mj_fwd_position mj_sensor_pos mj_energy_pos mj_fwd_velocity mj_sensor_vel mj_energy_vel
    mj_fwd_actuation mj_fwd_acceleration mj_fwd_constraint mj_sensor_acc mj_check_pos mj_check_vel mj_check_acc
    mj_inv_position mj_inv_velocity mj_inv_constraint mj_compare_fwd_inv
  ].freeze
  SUBCOMPONENTS = %i[
    mj_kinematics mj_com_pos mj_camlight mj_flex mj_tendon mj_make_m mj_factor_m mj_crb mj_collision
    mj_make_constraint mj_island mj_transmission mj_project_constraint mj_com_vel mj_passive mj_subtree_vel
    mj_reference_constraint mj_rne_post_constraint
  ].freeze

  # Calls a function that fills an array with +size+ numbers.
  def result(size, name, *before, after: []) = zeros(size).tap { |array| mj.public_send(name, *before, array, *after) }

  # A ball resting on the floor.
  def resting = data.tap { data.qpos[2] = 0.095 }.then { mj.mj_forward(model, data) || data }

  def ball = id(MJOBJ_BODY, 'ball')

  def test_pipeline_matches_forward
    expected = data.qacc.to_a
    (PIPELINE + SUBCOMPONENTS).each { |name| mj.public_send(name, model, data) }

    assert_close expected, data.qacc, 1e-6
  end

  def test_integrators
    { mj_euler: MJINT_EULER, mj_implicit: MJINT_IMPLICIT }.each do |name, integrator|
      model.opt.integrator = integrator
      mj.mj_forward(model, data)
      time = data.time
      mj.public_send(name, model, data)

      assert_in_delta 0.002, data.time - time
    end
    mj.mj_runge_kutta(model, data, 4)

    assert_in_delta 0.006, data.time
  end

  def test_inertia_matrix
    full = zeros(model.nv**2)
    mj.mj_full_m(model, data, full)
    vector = Array.new(model.nv, &:to_f)
    product = result(model.nv, :mj_mul_m, model, data, after: [vector])
    mj.mju_mul_mat_vec(expected = zeros(model.nv), full, vector, model.nv, model.nv)

    assert_close expected, product, 1e-9
    assert_close vector, result(model.nv, :mj_solve_m, model, data, after: [product, 1]), 1e-6
    half = result(model.nv, :mj_mul_m2, model, data, after: [vector])

    assert_in_delta mj.mju_dot(vector, product, model.nv), mj.mju_dot(half, half, model.nv), 1e-6
    root = data.qLDiagInv.map { |value| Math.sqrt(value) }
    solved = result(model.nv, :mj_solve_m2, model, data, after: [product, root, 1])

    assert_in_delta mj.mju_dot(vector, product, model.nv), mj.mju_dot(solved, solved, model.nv), 1e-6
    mj.mj_add_m(model, data, sum = zeros(model.nv**2), nil, nil, nil)

    lower = full.each_with_index.map { |value, index| index % model.nv > index / model.nv ? 0.0 : value }

    assert_close lower, sum
  end

  def test_rne
    assert_close data.qfrc_bias, result(model.nv, :mj_rne, model, data, 0)
  end

  def test_constraint_update_and_contacts
    resting

    assert_operator data.ncon, :>, 0
    assert_equal data.ncon, data.contact.size
    assert_in_delta(-0.005, data.contact[0].dist, 1e-9)
    force = result(6, :mj_contact_force, model, data, 0)

    assert_operator force[0], :>, 0
    cost = [0.0]
    mj.mj_constraint_update(model, data, zeros(data.nefc), cost)

    assert_operator cost[0], :>=, 0
    contact = MjContact.new
    contact.dim = 1

    assert_equal 0, mj.mj_add_contact(model, data, contact)
    assert_operator mj.mj_max_contact(model, id(MJOBJ_GEOM, 'floor'), id(MJOBJ_GEOM, 'ball'), 0), :>=, 1
  end

  def test_constraint_jacobian
    resting
    vector = Array.new(model.nv, 1.0)
    product = result(data.nefc, :mj_mul_jac_vec, model, data, after: [vector])
    back = result(model.nv, :mj_mul_jac_t_vec, model, data, after: [product])

    assert_in_delta mj.mju_dot(product, product, data.nefc), mj.mju_dot(back, vector, model.nv), 1e-6
  end

  def test_solver_flags
    assert_equal [0, 1], [mj.mj_is_pyramidal(model), mj.mj_is_dual(model)].map { |flag| flag.clamp(0, 1) }.sort
    assert_includes [0, 1], mj.mj_is_sparse(model)
  end

  def test_state
    size = mj.mj_state_size(model, MJSTATE_FULLPHYSICS)
    state = zeros(size)
    mj.mj_get_state(model, data, state, MJSTATE_FULLPHYSICS)
    qpos = zeros(model.nq)
    mj.mj_extract_state(model, state, MJSTATE_FULLPHYSICS, qpos, MJSTATE_QPOS)

    assert_close data.qpos, qpos
    mj.mj_step(model, data)
    other = mj.mj_make_data(model)
    mj.mj_copy_state(model, data, other, MJSTATE_FULLPHYSICS)

    assert_close data.qpos, other.qpos
    mj.mj_set_state(model, data, state, MJSTATE_FULLPHYSICS)

    assert_in_delta 0.0, data.time
    mj.mj_delete_data(other)
  end

  def test_history_without_delay
    data.ctrl[0] = 0.5
    value = [0.0]
    pointer = mj.mj_read_ctrl(model, data, 0, 0, value, 0)

    assert_in_delta 0.5, pointer ? pointer.read_double : value[0]
    data.sensordata[0] = 0.25
    pointer = mj.mj_read_sensor(model, data, 0, 0, value, 0)

    assert_in_delta 0.25, pointer ? pointer.read_double : value[0]
  end

  def test_history_buffers
    xml = SCENE.sub('gear="2"', 'gear="2" delay="0.004" nsample="3"')
               .sub('joint="shoulder"/>', 'joint="shoulder" delay="0.004" nsample="3"/>')
    @spec = parse(xml)
    times = [-0.004, -0.002, 0.0]
    mj.mj_init_ctrl_history(model, data, 0, times, [1, 2, 3])
    mj.mj_init_sensor_history(model, data, 0, times, [4, 5, 6], 0)

    assert_operator data.history.size, :>, 6
    [1.0, 4.0].each { |value| assert_includes data.history.to_a, value }
  end

  def test_keyframe
    data.qpos[2] = 7.0
    mj.mj_set_keyframe(model, data, 0)

    assert_in_delta 7.0, model.key_qpos[2]
  end

  def test_jacobians_of_free_body
    identity = [1, 0, 0, 0, 1, 0, 0, 0, 1]
    { mj_jac_body: ball, mj_jac_body_com: ball, mj_jac_geom: id(MJOBJ_GEOM, 'ball'),
      mj_jac_site: id(MJOBJ_SITE, 'ball') }
      .each do |name, index|
        jacp = zeros(3 * model.nv)
        mj.public_send(name, model, data, jacp, zeros(3 * model.nv), index)

        assert_close(identity, jacp.each_slice(model.nv).flat_map { |row| row.first(3) })
      end
    mj.mj_jac(model, data, jacp = zeros(3 * model.nv), nil, [0, 0, 1], ball)

    assert_in_delta 1.0, jacp[0]
    mj.mj_jac_subtree_com(model, data, jacp, ball)

    assert_in_delta 1.0, jacp[0]
  end

  def test_other_jacobians
    data.qvel[6] = 1.0
    mj.mj_forward(model, data)
    size = 3 * model.nv
    mj.mj_jac_point_axis(model, data, zeros(size), axis = zeros(size), [1, 0, 1], [1, 0, 0], id(MJOBJ_BODY, 'arm'))

    assert_operator axis.map(&:abs).max, :>, 0
    mj.mj_jac_dot(model, data, dot = zeros(size), nil, [1.4, 0, 1], id(MJOBJ_BODY, 'arm'))

    assert_operator dot.map(&:abs).max, :>, 0
    assert_operator result(size, :mj_angmom_mat, model, data, after: [id(MJOBJ_BODY, 'arm')]).map(&:abs).max, :>, 0
  end

  def test_names
    assert_equal 'ball', mj.mj_id2name(model, MJOBJ_BODY, ball)
    assert_equal(-1, mj.mj_name2id(model, MJOBJ_BODY, 'missing'))
    assert_nil mj.mj_id2name(model, MJOBJ_BODY, 99)
    name = mj.mj_actuator_input_name(model, 0, 0)

    assert(name.nil? || name.is_a?(String))
  end

  def test_forces_and_velocities
    mj.mj_apply_ft(model, data, [0, 0, 2], [0, 0, 0], data.xipos.row(ball), ball, force = zeros(model.nv))

    assert_in_delta 2.0, force[2]
    data.qvel[0] = 3.0
    mj.mj_forward(model, data)

    assert_close [0, 0, 0, 3, 0, 0], result(6, :mj_object_velocity, model, data, MJOBJ_BODY, ball, after: [0])
    mj.mj_rne_post_constraint(model, data)

    assert_equal 6, result(6, :mj_object_acceleration, model, data, MJOBJ_BODY, ball, after: [0]).count(&:finite?)
  end

  def test_geometry
    floor = id(MJOBJ_GEOM, 'floor')
    segment = zeros(6)

    assert_in_delta 0.9, mj.mj_geom_distance(model, data, floor, id(MJOBJ_GEOM, 'ball'), 5, segment), 1e-6
    assert_in_delta 0.9, segment[5] - segment[2], 1e-6
    site = id(MJOBJ_SITE, 'ball')

    assert_equal([1, 0], [[0, 0, 1], [0, 0, 5]].map { |point| mj.mj_inside_site(model, data, site, point) })
    mj.mj_local2global(data, position = zeros(3), zeros(9), [0, 0, 1], [1, 0, 0, 0], ball, 0)

    assert_close [0, 0, 2], position
  end

  def test_positions
    moved = data.qpos.to_a
    velocity = zeros(model.nv).tap { |v| v[0] = 2.0 }
    mj.mj_integrate_pos(model, moved, velocity, 0.5)

    assert_in_delta 1.0, moved[0]
    assert_close velocity, result(model.nv, :mj_differentiate_pos, model, after: [0.5, data.qpos, moved])
    moved[3] = 2.0
    mj.mj_normalize_quat(model, moved)

    assert_in_delta 1.0, moved[3]
  end

  def test_total_mass
    mj.mj_set_totalmass(model, 10)

    assert_in_delta 10, mj.mj_get_totalmass(model)
  end

  def test_rays
    geom = [0]
    normal = zeros(3)

    assert_in_delta 1.9, mj.mj_ray(model, data, [0, 0, 3], [0, 0, -1], nil, true, -1, geom, normal)
    assert_equal id(MJOBJ_GEOM, 'ball'), geom[0]
    mj.mj_multi_ray(model, data, [0, 0, 3], [0, 0, -1, 0, 0, 1], nil, true, -1, ids = [0, 0], distances = zeros(2),
                    nil, 2, 100)

    assert_equal [geom[0], -1], ids
    assert_close [1.9, -1], distances
    assert_in_delta 1.8, mj.mj_ray_hfield(model, data, id(MJOBJ_GEOM, 'hill'), [3, 0, 2], [0, 0, -1], nil), 1e-6
    assert_operator mj.mj_ray_mesh(model, data, id(MJOBJ_GEOM, 'tetra'), data.xpos.row(ball), [0, 0, -1], nil), :>=, -1
    assert_in_delta 2, mj.mju_ray_geom([0, 0, 0], [1, 0, 0, 0, 1, 0, 0, 0, 1], [1, 0, 0], [0, 0, 3], [0, 0, -1],
                                       MJGEOM_SPHERE, nil)
  end

  def test_rays_on_soft_surfaces
    vertex = [0]
    distance = mj.mj_ray_flex(model, data, 0, false, false, true, false, 0, [-1.03, 0.02, 2], [0, 0, -1], vertex, nil)

    assert_in_delta 1.0, distance, 0.02
    assert_in_delta 1, mj.mju_ray_skin(1, 3, [0, 1, 2], [0, 0, 0, 1, 0, 0, 0, 1, 0], [0.2, 0.2, 1], [0, 0, -1], vertex)
  end

  def test_finite_differences
    size = (2 * model.nv) + model.na
    mj.mjd_transition_fd(model, data, 1e-6, true, transition = zeros(size**2), zeros(size * model.nu), nil, nil)

    assert_in_delta 1.0, transition[0], 1e-6
    mj.mjd_inverse_fd(model, data, 1e-6, false, nil, nil, inertia = zeros(model.nv**2), nil, nil, nil, nil)

    assert_in_delta model.body_mass[ball], inertia[0], 1e-4
  end

  def test_quaternion_derivatives
    mj.mjd_sub_quat([1, 0, 0, 0], [1, 0, 0, 0], left = zeros(9), zeros(9))

    assert_close [1, 0, 0, 0, 1, 0, 0, 0, 1], left
    mj.mjd_quat_integrate([0, 0, 0], 1, turn = zeros(9), zeros(9), zeros(3))

    assert_close left, turn
  end

  def test_printing
    in_tmpdir do |dir|
      mj.mj_print_model(model, "#{dir}/model.txt")
      mj.mj_print_formatted_model(model, "#{dir}/model2.txt", '%.3f')
      mj.mj_print_data(model, data, "#{dir}/data.txt")
      mj.mj_print_formatted_data(model, data, "#{dir}/data2.txt", '%.3f')

      assert(Dir["#{dir}/*.txt"].all? { |file| File.size(file) > 1000 })
      assert_equal 4, Dir["#{dir}/*.txt"].size
    end
    schema = +''

    assert_operator mj.mj_print_schema(nil, schema, 200_000, 0, 0), :>, 0
    assert_match(/mujoco/, schema)
  end

  def test_matrix_printing
    skip 'Ruby cannot capture the output of another C library on Windows' if FFI::Platform.windows?

    output, = capture_subprocess_io do
      mj.mju_print_mat([1, 2, 3, 4], 2, 2)
      mj.mju_print_mat_sparse([1, 2], 2, [1, 1], [0, 1], [0, 1])
      flush_c_output
    end

    assert_match(/1.*2.*\n.*3.*4/, output)
  end

  # C keeps its own buffer for standard output.
  def flush_c_output
    FFI::Function.new(:int, [:pointer], FFI::DynamicLibrary.open(nil, 1).find_function('fflush')).call(nil)
  end
end
