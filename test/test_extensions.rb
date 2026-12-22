# frozen_string_literal: true

require_relative 'test_helper'

# Plugins, resources, thread pool and batched simulation.
class TestExtensions < MuJoCoTest
  def batch(count = 3, persistent: false)
    config = MjBatchConfig.new
    mj.mjb_default_config(config)
    config.nthread = 2
    config.persistent = persistent
    error = +''
    mj.mjb_make_batch(model, count, config, error, 200) || flunk(error)
  end

  def with_batch(...)
    batch = batch(...)
    yield batch
  ensure
    mj.mjb_delete_batch(batch) if batch
  end

  def test_plugin_written_in_ruby
    plugin = MjpPlugin.new
    mj.mjp_default_plugin(plugin)
    computed = 0
    plugin.name = 'ruby.passive'
    plugin.capabilityflags = MJPLUGIN_PASSIVE
    plugin.nstate = ->(_model, _instance) { 0 }
    plugin.compute = ->(_model, _data, _instance, _capability) { computed += 1 }
    slot = mj.mjp_register_plugin(plugin)

    assert_equal slot + 1, mj.mjp_plugin_count
    assert_equal 'ruby.passive', mj.mjp_get_plugin_at_slot(slot).name
    assert_equal 'ruby.passive', mj.mjp_get_plugin('ruby.passive', found = [0]).name
    assert_equal slot, found[0]
    @spec = parse(<<~XML)
      <mujoco>
        <extension><plugin plugin="ruby.passive"><instance name="one"/></plugin></extension>
        <worldbody><body><joint/><geom size=".1"/><plugin instance="one"/></body></worldbody>
      </mujoco>
    XML
    mj.mj_step(model, data)

    assert_operator computed, :>, 0
    assert_nil mj.mj_get_plugin_config(model, 0, 'missing')
  end

  def test_plugin_libraries
    seen = []
    in_tmpdir { |dir| mj.mj_load_all_plugin_libraries(dir, ->(name, _first, _count) { seen << name }) }

    assert_empty seen
    path = ENV.fetch('MUJOCO_PLUGIN_LIB') { skip 'MUJOCO_PLUGIN_LIB is not set' }
    before = mj.mjp_plugin_count
    mj.mj_load_plugin_library(path)

    assert_operator mj.mjp_plugin_count, :>, before
  end

  def test_signed_distance_functions
    path = ENV.fetch('MUJOCO_SDF_LIB') { skip 'MUJOCO_SDF_LIB is not set' }
    mj.mj_load_plugin_library(path)
    @spec = parse(<<~XML)
      <mujoco>
        <extension><plugin plugin="mujoco.sdf.torus"><instance name="torus"/></plugin></extension>
        <asset><mesh name="torus"><plugin instance="torus"/></mesh></asset>
        <worldbody><body><freejoint/><geom type="sdf" mesh="torus"><plugin instance="torus"/></geom></body></worldbody>
      </mujoco>
    XML
    plugin = mj.mjc_get_sdf(model, 0)

    assert_equal 'mujoco.sdf.torus', plugin.name
    sdf = MjSDF.new
    sdf.plugin = FFI::MemoryPointer.new(:pointer).write_pointer(plugin)
    sdf.id = [0]
    sdf.type = MJSDFTYPE_SINGLE
    sdf.geomtype = [MJGEOM_SDF]

    assert_operator mj.mjc_distance(model, data, sdf, [5, 0, 0]), :>, 0
    mj.mjc_gradient(model, data, sdf, gradient = zeros(3), [5, 0, 0])

    assert_operator gradient[0], :>, 0
  end

  def test_resource_provider_written_in_ruby
    content = FFI::MemoryPointer.from_string(SCENE)
    provider = MjpResourceProvider.new
    mj.mjp_default_provider(provider)
    provider.prefix = 'ruby'
    provider.open = ->(_resource) { 1 }
    provider.read = lambda do |_resource, buffer|
      buffer.write_pointer(content)
      SCENE.bytesize
    end
    provider.close = ->(_resource) {}
    slot = mj.mjp_register_provider(provider)

    assert_operator mj.mjp_provider_count, :>=, 1
    assert_equal 'ruby', mj.mjp_get_provider_at_slot(slot).prefix
    assert_equal 'ruby', mj.mjp_find_provider('ruby:scene.xml').prefix
    resource = mj.mju_open_resource(nil, 'ruby:scene.xml', nil, +'', 200)
    buffer = FFI::MemoryPointer.new(:pointer)

    assert_equal SCENE.bytesize, mj.mju_read_resource(resource, buffer)
    assert_equal SCENE, buffer.read_pointer.read_string.force_encoding('UTF-8')
    assert_kind_of Integer, mj.mju_is_modified_resource(resource, '')
    mj.mju_get_resource_dir(resource, FFI::MemoryPointer.new(:pointer), length = [0])

    assert_operator length[0], :>=, 0
    mj.mju_close_resource(resource)
    loaded = mj.mj_load_xml('ruby:scene.xml', nil, error = +'', 200)

    refute_nil loaded, error
    mj.mj_delete_model(loaded)
  end

  def test_write_and_decode_resource
    in_tmpdir do |dir|
      written = mj.mju_write_resource("#{dir}/scene.xml", SCENE, SCENE.bytesize, nil, +'', 200)

      assert_equal SCENE.bytesize, written
      resource = mj.mju_open_resource(dir, 'scene.xml', nil, +'', 200)
      decoded = mj.mju_decode_resource(resource, 'text/xml', nil, error = +'', 200)

      assert(decoded || !error.empty?)
      mj.mj_delete_spec(decoded) if decoded
      mj.mju_close_resource(resource)
    end
  end

  def test_decoder_and_encoder
    decoder = MjpDecoder.new
    mj.mjp_default_decoder(decoder)
    decoder.content_type = 'model/ruby'
    decoder.extension = '.rbm'
    decoder.can_decode = ->(_resource) { 1 }
    decoder.decode = ->(_resource, _vfs) {}
    mj.mjp_register_decoder(decoder)
    encoder = MjpEncoder.new
    mj.mjp_default_encoder(encoder)
    encoder.content_type = 'model/ruby'
    encoder.extension = '.rbm'
    encoder.encode = ->(*) { 0 }
    encoder.close_resource = ->(_resource) {}
    mj.mjp_register_encoder(encoder)

    assert_equal 'model/ruby', mj.mjp_find_encoder('a.rbm', 'model/ruby').content_type
    in_tmpdir do |dir|
      File.write("#{dir}/a.rbm", 'x')
      resource = mj.mju_open_resource(dir, 'a.rbm', nil, +'', 200)

      assert_equal 'model/ruby', mj.mjp_find_decoder(resource, 'model/ruby').content_type
      mj.mju_close_resource(resource)
    end
  end

  def test_archive_provider
    provider = MjpResourceProvider.new
    mj.mjp_default_provider(provider)
    provider.prefix = '.rbz'
    provider.mount = ->(_resource) { 1 }
    provider.unmount = ->(_resource) { 1 }
    provider.open = ->(_resource) { 0 }
    provider.read = ->(_resource, _buffer) { 0 }
    provider.close = ->(_resource) {}
    before = mj.mjp_archive_provider_count
    mj.mjp_register_archive_provider(provider)

    assert_equal before + 1, mj.mjp_archive_provider_count
    assert_equal '.rbz', mj.mjp_find_archive_provider('robot.rbz').prefix
    vfs = MjVFS.new.tap { |empty| mj.mj_default_vfs(empty) }

    assert_kind_of Integer, mj.mj_mount_vfs(vfs, 'robot', provider)
    mj.mj_delete_vfs(vfs)
  end

  def test_thread_pool
    mj.mju_threadpool(data, 2)
    10.times { mj.mj_step(model, data) }

    assert_in_delta 0.02, data.time
    mj.mju_threadpool(data, 0)
  end

  def test_batch_properties
    with_batch(persistent: true) do |batch|
      assert_equal [3, 2, 1], [mj.mjb_nsim(batch), mj.mjb_nthread(batch), mj.mjb_persistent(batch)]
      assert_equal model.nq, mj.mjb_model(batch).nq
      assert_equal mj.mj_state_size(model, MJSTATE_INTEGRATION), mj.mjb_nstate(batch)
      refute_nil mj.mjb_state(batch)
      assert_equal 0, mj.mjb_warning(batch).number
      mj.mjb_state_component(batch, MJSTATE_QPOS, size = [0])

      assert_equal model.nq, size[0]
    end
  end

  def test_batch_steps_like_single_simulation
    with_batch do |batch|
      positions = mj.mjb_output(batch, 'xpos', nil, nil)

      assert_equal 0, mj.mjb_step(batch, nil, 0, 5, MJSTAGE_ACC)
      5.times { mj.mj_step(model, data) }
      mj.mj_forward(model, data)

      assert_close data.xpos, positions.read_array_of_double(model.nbody * 3)
      assert_equal [0, 0, 0], mj.mjb_status(batch).read_array_of_int(3)
      assert_equal '', mj.mjb_error(batch, 0)
      mj.mjb_get_data(batch, 1, data)
      mj.mjb_get_model(batch, 1, model)

      assert_in_delta 0.01, data.time
      assert_equal 0, mj.mjb_reset(batch, [0], 1, [0], MJSTAGE_ACC)
      assert_equal 0, mj.mjb_forward(batch, nil, 0, MJSTAGE_ACC)
      assert_in_delta 2.0, positions.get_double(5 * 8)
    end
  end

  def test_batch_model_fields
    with_batch do |batch|
      assert_nil mj.mjb_expanded(batch, 'body_mass', nil, nil)
      masses = mj.mjb_expand(batch, 'body_mass', size = [0], width = [0])

      assert_equal [model.nbody, 8], [size[0], width[0]]
      assert_equal masses, mj.mjb_expanded(batch, 'body_mass', nil, nil)
      assert_equal 0, mj.mjb_set_const(batch, nil, 0)
    end
  end

  def test_batch_with_own_models
    with_batch do |batch|
      models = FFI::MemoryPointer.new(:pointer, 3).write_array_of_pointer([model.to_ptr] * 3)
      mj.mjb_set_models(batch, models)

      assert_equal 0, mj.mjb_step(batch, nil, 0, 1, MJSTAGE_ACC)
      mj.mjb_set_models(batch, nil)
    end
  end

  def test_batch_rollout_and_ruby_callback
    with_batch do |batch|
      control = Array.new(3 * 4 * model.nu, 0.1)
      record = MjBatchRecord.new
      record.field = 'xpos'
      record.buf = output = FFI::MemoryPointer.new(:double, 3 * 4 * 3 * model.nbody)

      assert_equal 0, mj.mjb_rollout(batch, nil, 0, 4, control, MJSTATE_CTRL, record, 1)
      assert_operator output.get_double(8 * 5), :>, 0.9
      visited = Queue.new
      failed = mj.mjb_apply(batch, nil, 0, ->(model, _data, sim, _arg) { visited << [model.nq, sim] }, nil, 0)

      assert_equal 0, failed
      assert_equal [0, 1, 2], Array.new(3) { visited.pop.last }.sort
    end
  end
end
