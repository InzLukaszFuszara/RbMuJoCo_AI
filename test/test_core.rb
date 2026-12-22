# frozen_string_literal: true

require_relative 'test_helper'

# Loading, compiling, initialization, main simulation, errors and memory.
class TestCore < MuJoCoTest
  def test_version
    assert_equal '4.2.0', mj.mj_version_string
    assert_equal MJVERSION_HEADER, mj.mj_version
  end

  def test_parse_reports_error_in_ruby_string
    error = +''

    assert_nil mj.mj_parse_xml_string('<foo/>', nil, error, 200)
    assert_match(/XML Error/, error)
  end

  def test_xml_files
    in_tmpdir do |dir|
      path = File.join(dir, 'scene.xml')
      File.write(path, SCENE)
      loaded = mj.mj_load_xml(path, nil, +'', 200)

      assert_equal 1, mj.mj_save_last_xml("#{dir}/last.xml", loaded, +'', 200)
      assert_equal 0, mj.mj_save_xml(spec.tap { model }, "#{dir}/saved.xml", +'', 200)
      assert_match(/<mujoco/, File.read("#{dir}/last.xml"))
      [mj.mj_parse_xml("#{dir}/saved.xml", nil, +'', 200), mj.mj_parse(path, nil, nil, +'', 200)].each do |parsed|
        refute_nil parsed
        mj.mj_delete_spec(parsed)
      end
      mj.mj_free_last_xml
      mj.mj_delete_model(loaded)
    end
  end

  def test_save_xml_string
    model
    xml = +''

    assert_equal 0, mj.mj_save_xml_string(spec, xml, 50_000, +'', 200)
    assert_match(/<mujoco model="scene">/, xml)
  end

  def test_xml_dependencies_accept_string_vector
    in_tmpdir do |dir|
      File.write("#{dir}/a.xml", '<mujoco/>')
      # A skin owns a string vector that can receive the names.
      names = mj.mjs_add_skin(spec).bodyname
      mj.mju_get_xml_dependencies("#{dir}/a.xml", names)

      assert_equal "#{dir}/a.xml", mj.mjs_get_in_string_vec(names, 0)
    end
  end

  def test_recompile_and_copy_back
    data.qpos[2] = 3.0
    mj.mj_copy_back(spec, model)

    assert_equal 0, mj.mj_recompile(spec, nil, model, data)
    assert_in_delta 3.0, data.qpos[2]
  end

  def test_encode_and_embed_assets
    embedded = mj.mj_embed_assets(model, +'', 200)

    refute_nil embedded
    mj.mj_delete_model(embedded)
    error = +''

    assert_equal(-1, mj.mj_encode(spec, model, 'scene.unknown', 'x/unknown', nil, error, 200))
  end

  def test_load_texture
    pixels, width, height, space = Array.new(4) { FFI::MemoryPointer.new(:pointer) }
    status = mj.mj_load_texture(model, 0, pixels, width, height, space, +'', 200)

    assert_kind_of Integer, status
    mj.mju_free(pixels.read_pointer) unless pixels.read_pointer.null?
  end

  def test_virtual_file_system
    vfs = MjVFS.new
    mj.mj_default_vfs(vfs)

    assert_equal 0, mj.mj_add_buffer_vfs(vfs, 'scene.xml', SCENE, SCENE.bytesize)
    assert_equal 1, mj.mj_contains_buffer_vfs(vfs, 'scene.xml')
    in_tmpdir do |dir|
      File.write("#{dir}/file.xml", SCENE)

      assert_equal 0, mj.mj_add_file_vfs(vfs, dir, 'file.xml')
      assert_equal 1, mj.mj_contains_file_vfs(vfs, dir, 'file.xml')
    end
    loaded = mj.mj_load_xml('scene.xml', vfs, +'', 200)

    refute_nil loaded
    assert_equal 0, mj.mj_delete_file_vfs(vfs, 'scene.xml')
    assert_equal(-1, mj.mj_unmount_vfs(vfs, 'missing'))
    mj.mj_delete_model(loaded)
    mj.mj_delete_vfs(vfs)
  end

  def test_asset_cache
    cache = mj.mj_get_cache
    capacity = mj.mj_get_cache_capacity(cache)

    assert_equal 1_000_000, mj.mj_set_cache_capacity(cache, 1_000_000)
    mj.mj_set_cache_capacity(cache, capacity)
    mj.mj_clear_cache(cache)

    assert_equal 0, mj.mj_get_cache_size(cache)
  end

  def test_steps_agree
    other = mj.mj_copy_data(nil, model, data)
    mj.mj_step(model, data)
    mj.mj_step1(model, other)
    mj.mj_step2(model, other)

    assert_in_delta 0.002, data.time
    assert_close data.qpos, other.qpos
    mj.mj_delete_data(other)
  end

  def test_inverse_recovers_applied_force
    data.qfrc_applied[2] = 5.0
    mj.mj_forward(model, data)
    mj.mj_inverse(model, data)

    assert_in_delta 5.0, data.qfrc_inverse[2], 1e-6
    mj.mj_forward_skip(model, data, MJSTAGE_VEL, 1)
    mj.mj_inverse_skip(model, data, MJSTAGE_VEL, 1)

    assert_in_delta 5.0, data.qfrc_inverse[2], 1e-6
  end

  def test_defaults
    option = MjOption.new
    mj.mj_default_option(option)

    assert_equal [0.0, 0.0, -9.81], option.gravity.to_a
    visual = MjVisual.new
    mj.mj_default_visual(visual)

    assert_in_delta 45.0, visual.global.fovy
    range = MjLROpt.new
    mj.mj_default_lr_opt(range)

    assert_operator range.timestep, :>, 0
    mj.mj_default_sol_ref_imp(solref = zeros(2), zeros(5))

    assert_close [0.02, 1], solref
  end

  def test_model_copies_and_buffers
    copy = mj.mj_copy_model(nil, model)
    size = mj.mj_size_model(model)
    buffer = FFI::MemoryPointer.new(:char, size)
    mj.mj_save_model(model, nil, buffer, size)
    loaded = mj.mj_load_model_buffer(buffer, size)
    in_tmpdir do |dir|
      mj.mj_save_model(model, "#{dir}/scene.mjb", nil, 0)
      from_file = mj.mj_load_model("#{dir}/scene.mjb", nil)

      assert_equal model.nq, from_file.nq
      mj.mj_delete_model(from_file)
    end

    assert_equal [model.nq] * 2, [copy, loaded].map(&:nq)
    [copy, loaded].each { |item| mj.mj_delete_model(item) }
  end

  def test_resets
    data.ctrl[0] = 1.0
    mj.mj_reset_ctrl(model, data)

    assert_in_delta 0.0, data.ctrl[0]
    mj.mj_reset_data_keyframe(model, data, 0)

    assert_in_delta 0.5, data.qpos[7]
    mj.mj_reset_data(model, data)

    assert_in_delta 0.0, data.qpos[7]
    mj.mj_reset_data_debug(model, data, 1)

    assert_in_delta 0.0, data.time
  end

  def test_stack
    mj.mj_mark_stack(data)
    numbers = mj.mj_stack_alloc_num(data, 4)
    numbers.write_array_of_double([1, 2, 3, 4])

    assert_equal 0, mj.mj_stack_alloc_byte(data, 64, 32).address % 32
    refute_nil mj.mj_stack_alloc_int(data, 3)
    mj.mj_free_stack(data)

    assert_equal 0, data.pstack
  end

  def test_constants_and_length_range
    mj.mj_set_const(model, data)
    options = MjLROpt.new
    mj.mj_default_lr_opt(options)

    assert_equal 1, mj.mj_set_length_range(model, data, 0, options, +'', 200)
  end

  def test_spec_lifecycle
    empty = mj.mj_make_spec
    copy = mj.mj_copy_spec(spec)

    assert_equal 'scene', mj.mjs_get_string(copy.modelname)
    assert_equal 0, mj.mjs_set_deep_copy(copy, 1)
    assert_equal(-1, mj.mjs_activate_plugin(copy, 'missing.plugin'))
    [empty, copy].each { |item| mj.mj_delete_spec(item) }
  end

  def test_compile_errors_and_timer
    broken = parse('<mujoco><worldbody><body><joint/></body></worldbody></mujoco>')

    assert_nil mj.mj_compile(broken, nil)
    assert_match(/mass and inertia/, mj.mjs_get_error(broken))
    assert_equal 0, mj.mjs_is_warning(broken)
    assert_equal 0, mj.mjs_num_warnings(broken)
    assert_nil mj.mjs_get_warning(broken, 0)
    refute_nil mj.mjs_get_timer(broken)
    mj.mj_delete_spec(broken)
  end

  def test_nil_and_wrong_struct_are_rejected
    assert_raises(ArgumentError) { mj.mj_step(nil, nil) }
    assert_raises(TypeError) { mj.mj_step(data, model) }
    assert_raises(ArgumentError) { mj.mju_norm3([1, 2]) }
  end
end
