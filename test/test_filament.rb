# frozen_string_literal: true

require_relative 'test_helper'

# Filament renderer. Drawing uses Vulkan, on a machine without a graphics card in software.
class TestFilament < MuJoCoTest
  SIZE = 64
  OPTIONS = %w[
    Shadow Material Headlight Skybox Haze Fog Bloom Vignette Reflection DepthOfField Dithering ColorGrading
    Antialiasing AmbientOcclusion Render
  ].freeze

  # The engine starts slowly, so all tests share one context.
  def self.context
    @context ||= begin
      config = MuJoCo::MjrfContextConfig.new
      MuJoCo.mjrf_default_context_config(config)
      config.graphics_api = MuJoCo::MJGRAPHICS_API_VULKAN
      config.software_rendering = true
      Minitest.after_run { MuJoCo.mjrf_destroy_context(@context) }
      MuJoCo.mjrf_create_context(config)
    end
  end

  def setup
    skip 'MUJOCO_FILAMENT_LIB is not set' unless ENV.key?('MUJOCO_FILAMENT_LIB')
  end

  def context = self.class.context

  # A struct filled by its mjrf_default function.
  def default(name)
    function = "mjrf_default#{name}"
    MuJoCo.const_get("Mjrf#{name}").new.tap { |struct| MuJoCo::Native.call(function.to_sym, struct) }
  end

  def test_defaults_of_options
    OPTIONS.each { |name| default("#{name}Opts") }

    assert default('RenderOpts').post_processing
    mj.mjrf_model_render_opts(options = default('RenderOpts'), model)

    assert options.post_processing
    assert_in_delta 0, default('FrameStats').frame_rate
  end

  def test_renderer_info
    info = MjrRendererInfo.new
    mj.mjrf_get_renderer_info(context, info)

    assert_equal %w[filament vulkan], [info.renderer, info.backend]
  end

  def texture(type: MJTEXTURE_2D, faces: 1)
    config = default('TextureConfig')
    config.width = 2
    config.height = 2 * faces
    config.format = MJPIXEL_FORMAT_RGB8
    config.sampler_type = type
    mj.mjrf_create_texture(context, config).tap do |texture|
      data = default('TextureData')
      data.bytes = "\xFF\x00\x00".b * (4 * faces)
      data.num_bytes = 12 * faces
      mj.mjrf_upload_texture(texture, data)
      mj.mjrf_flush(context)
    end
  end

  def test_textures
    texture = texture()

    assert_equal [2, 2, MJTEXTURE_2D],
                 [mj.mjrf_get_texture_width(texture), mj.mjrf_get_texture_height(texture),
                  mj.mjrf_get_texture_sampler_type(texture)]
    mj.mjrf_destroy_texture(texture)
  end

  def light(type = MJLIGHT_DIRECTIONAL)
    params = default('LightParams')
    params.type = type
    params.intensity = 50_000
    mj.mjrf_create_light(context, params)
  end

  def test_light_setters
    spot = light(MJLIGHT_SPOT)
    mj.mjrf_set_light_active(spot, true)
    mj.mjrf_set_light_cast_shadow(spot, false)
    mj.mjrf_set_light_color(spot, [1, 1, 1])
    mj.mjrf_set_light_intensity(spot, 100)
    mj.mjrf_set_light_range(spot, 10)
    mj.mjrf_set_light_cutoff(spot, 30)
    mj.mjrf_set_light_softness(spot, 0.5)
    mj.mjrf_set_light_bulb_radius(spot, 0.1)
    mj.mjrf_set_light_shadow_map_size(spot, 512)
    mj.mjrf_set_light_pose(spot, [0, 0, 3], [0, 0, -1])

    assert_equal MJLIGHT_SPOT, mj.mjrf_get_light_type(spot)
    mj.mjrf_destroy_light(spot)
  end

  # A single triangle in the plane z = 0.
  def triangle
    config = default('MeshConfig')
    config.max_vertices = config.max_indices = 3
    config.num_attributes = 1
    config.attributes[0].usage = MJVERTEX_ATTRIBUTE_USAGE_POSITION
    config.attributes[0].type = MJVERTEX_ATTRIBUTE_TYPE_FLOAT3
    config.index_type = MJINDEX_TYPE_U16
    mj.mjrf_create_mesh(context, config).tap { |mesh| mj.mjrf_upload_mesh(mesh, triangle_data) }
  end

  def triangle_data
    @vertices = FFI::MemoryPointer.new(:float, 9).write_array_of_float([-1, -1, 0, 1, -1, 0, 0, 1, 0])
    @indices = FFI::MemoryPointer.new(:uint16, 3).write_array_of_uint16([0, 1, 2])
    default('MeshData').tap do |data|
      data.num_vertices = data.num_indices = 3
      data[:vertices][0] = @vertices
      data.indices = @indices
      data.compute_bounds = true
    end
  end

  def renderable
    mj.mjrf_create_renderable(context, default('RenderableParams')).tap do |item|
      mj.mjrf_set_renderable_geom_mesh(item, MJGEOM_SPHERE, 16, 16, 4)
      mj.mjrf_set_renderable_pose(item, [0, 0, 0], [1, 0, 0, 0, 1, 0, 0, 0, 1])
      mj.mjrf_set_renderable_size(item, [0.5, 0.5, 0.5])
      mj.mjrf_set_renderable_cast_shadow(item, false)
    end
  end

  def test_material_and_mesh
    item = renderable
    material = default('Material')
    material.color = [1, 0, 0, 1]
    mj.mjrf_set_renderable_material(item, material)
    mj.mjrf_get_renderable_material(item, copy = MjrfMaterial.new)

    assert_equal [1, 0, 0, 1], copy.color.to_a
    mesh = triangle
    mj.mjrf_set_renderable_mesh(item, mesh, 0, 3)
    mj.mjrf_destroy_renderable(item)
    mj.mjrf_destroy_mesh(mesh)
  end

  # Looks at the origin along the y axis.
  def camera
    MjvGLCamera.new.tap do |camera|
      camera.pos = [0, -3, 0]
      camera.forward = [0, 1, 0]
      camera.up = [0, 0, 1]
      camera.frustum_width = 0.05
      camera.frustum_bottom = -0.05
      camera.frustum_top = 0.05
      camera.frustum_near = 0.1
      camera.frustum_far = 50
    end
  end

  def target
    config = default('RenderTargetConfig')
    config.width = config.height = SIZE / 2
    config.color_format = MJPIXEL_FORMAT_RGB8
    config.depth_format = MJPIXEL_FORMAT_DEPTH32F
    mj.mjrf_create_render_target(context, config).tap { |item| mj.mjrf_resize_render_target(item, SIZE, SIZE) }
  end

  def draw(scene, target)
    request = default('RenderRequest')
    request.scene = scene
    request.camera = camera
    request.viewport = MjrRect.new.tap { |rect| rect.width = rect.height = SIZE }
    request.target = target
    read = default('ReadRequest')
    read.target = target
    read.output = pixels = FFI::MemoryPointer.new(:uint8, SIZE * SIZE * 3)
    read.num_bytes = pixels.size
    @frame = mj.mjrf_render(context, request, 1, read, 1)
    mj.mjrf_wait_for_frame(context, @frame)
    pixels.read_array_of_uint8(pixels.size).each_slice(3).to_a
  end

  def test_draw_sphere_with_vulkan
    scene = mj.mjrf_create_scene(context, default('SceneParams'))
    mj.mjrf_configure_scene_from_model(scene, model)
    mj.mjrf_set_scene_msaa(scene, 1)
    mj.mjrf_set_clear_color(context, [0, 0, 1])
    sky = texture(type: MJTEXTURE_CUBE, faces: 6)
    mj.mjrf_set_scene_skybox(scene, sky)
    mj.mjrf_set_scene_skybox(scene, nil)
    sphere = renderable
    sun = light
    mj.mjrf_set_light_pose(sun, [0, -3, 3], [0, 1, -1])
    mj.mjrf_add_scene_renderable(scene, sphere)
    mj.mjrf_add_scene_light(scene, sun)
    image = draw(scene, output = target)

    refute_equal image[0], image[(SIZE * SIZE / 2) + (SIZE / 2)]
    mj.mjrf_get_frame_stats(context, @frame, stats = default('FrameStats'))

    assert_operator stats.frame_rate, :>=, 0
    mj.mjrf_remove_scene_renderable(scene, sphere)
    mj.mjrf_remove_scene_light(scene, sun)
    mj.mjrf_destroy_renderable(sphere)
    mj.mjrf_destroy_light(sun)
    mj.mjrf_destroy_render_target(output)
    mj.mjrf_destroy_scene(scene)
    mj.mjrf_destroy_texture(sky)
  end
end
