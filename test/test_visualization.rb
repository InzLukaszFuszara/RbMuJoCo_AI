# frozen_string_literal: true

require_relative 'test_helper'

# Abstract scene, camera and perturbation functions. They need no graphics.
class TestVisualization < MuJoCoTest
  def scene
    @scene ||= MjvScene.new.tap do |scene|
      mj.mjv_default_scene(scene)
      mj.mjv_make_scene(model, scene, 200)
    end
  end

  def camera = @camera ||= MjvCamera.new.tap { |camera| mj.mjv_default_free_camera(model, camera) }
  def option = @option ||= MjvOption.new.tap { |option| mj.mjv_default_option(option) }
  def perturb = @perturb ||= MjvPerturb.new.tap { |perturb| mj.mjv_default_perturb(perturb) }

  def updated_scene
    mj.mjv_update_scene(model, data, option, perturb, camera, MJCAT_ALL, scene)
    scene
  end

  def teardown
    mj.mjv_free_scene(@scene) if @scene
    super
  end

  def test_update_scene
    assert_operator updated_scene.ngeom, :>=, 5
    count = scene.ngeom
    mj.mjv_add_geoms(model, data, option, perturb, MJCAT_DYNAMIC, scene)

    assert_operator scene.ngeom, :>, count
    mj.mjv_make_lights(model, data, scene)

    assert_operator scene.nlight, :>=, 1
    mj.mjv_update_camera(model, data, camera, scene)
    mj.mjv_update_skin(model, data, scene)
    in_tmpdir do |dir|
      mj.mj_print_scene(scene, "#{dir}/scene.txt")
      mj.mj_print_formatted_scene(scene, "#{dir}/scene2.txt", '%.2f')

      assert(Dir["#{dir}/*"].all? { |file| File.size(file).positive? })
    end
  end

  def test_camera_motion
    mj.mjv_default_camera(plain = MjvCamera.new)

    assert_equal MJCAMERA_FREE, plain.type
    azimuth = camera.azimuth
    mj.mjv_move_camera(model, MJMOUSE_ROTATE_H, 0.1, 0, camera)

    refute_in_delta azimuth, camera.azimuth
    head, forward, up, right = Array.new(4) { zeros(3) }
    mj.mjv_camera_frame(head, forward, up, right, data, camera)

    assert_in_delta 1, mj.mju_norm3(forward)
    mj.mjv_camera_frustum(zeros(2), zeros(2), depth = zeros(2), model, camera)

    assert_operator depth[1], :>, depth[0]
  end

  def test_gl_cameras
    updated_scene
    left, right = scene.camera.to_a
    middle = mj.mjv_average_camera(left, right)

    assert_kind_of MjvGLCamera, middle
    assert_in_delta 1, mj.mjv_camera2gl_camera(model, data, camera).forward.sum { |x| x**2 }, 1e-5
    assert_operator mj.mjv_frustum_height(scene), :>, 0
  end

  def test_room_and_model_frames
    updated_scene
    position = zeros(3)
    mj.mjv_room2model(position, zeros(4), [1, 2, 3], [1, 0, 0, 0], scene)
    mj.mjv_model2room(back = zeros(3), zeros(4), position, [1, 0, 0, 0], scene)

    assert_close [1, 2, 3], back
    mj.mjv_camera_in_model(model_head = zeros(3), zeros(3), zeros(3), scene)
    mj.mjv_camera_in_room(room_head = zeros(3), zeros(3), zeros(3), scene)

    assert_close model_head, room_head
    mj.mjv_align_to_camera(aligned = zeros(3), [1, 0, 0], [0, 1, 0])

    assert_in_delta 1, mj.mju_norm3(aligned)
    mj.mjv_move_model(model, MJMOUSE_MOVE_V, 0.1, 0.1, [0, 0, 1], scene)
  end

  def test_perturbation
    updated_scene
    body = perturb.select = id(MJOBJ_BODY, 'ball')
    mj.mjv_init_perturb(model, data, scene, perturb)
    perturb.active = MJPERT_TRANSLATE
    mj.mjv_move_perturb(model, data, MJMOUSE_MOVE_V, 0.5, 0.5, scene, perturb)
    mj.mjv_apply_perturb_force(model, data, perturb)

    assert_operator mj.mju_norm3(data.xfrc_applied.row(body).first(3)), :>, 0
    height = data.qpos.to_a
    mj.mjv_apply_perturb_pose(model, data, perturb, 1)

    refute_equal height, data.qpos.to_a
  end

  def test_select
    camera.type = MJCAMERA_FIXED
    camera.fixedcamid = id(MJOBJ_CAMERA, 'front')
    updated_scene
    selected = mj.mjv_select(model, data, option, 4.0 / 3, 0.5, 0.5, scene, zeros(3), [0], [0], [0])

    assert_operator selected, :>=, -1
  end

  def test_geoms_and_figure
    geom = MjvGeom.new
    mj.mjv_init_geom(geom, MJGEOM_BOX, [1, 2, 3], zeros(3), nil, [1, 0, 0, 1])

    assert_equal [1, 2, 3], geom.size.to_a
    mj.mjv_connector(geom, MJGEOM_CAPSULE, 0.1, [0, 0, 0], [0, 0, 2])

    assert_close [0, 0, 1], geom.pos
    figure = MjvFigure.new
    mj.mjv_default_figure(figure)
    figure.title = 'Energy'

    assert_equal 'Energy', figure.title
  end

  def test_copies_for_rendering
    copy = mj.mj_copy_model(nil, model)
    mj.mjv_copy_model(copy, model)
    target = mj.mjv_copy_data(nil, model, data)

    assert_close data.qpos, target.qpos
    mj.mj_delete_data(target)
    mj.mj_delete_model(copy)
  end
end
