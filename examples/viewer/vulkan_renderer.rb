# frozen_string_literal: true

require 'rb_mujoco'

# Draws an mjvScene with the Filament renderer on Vulkan and returns the pixels.
class VulkanRenderer
  include MuJoCo

  BACKGROUND = [0.75, 0.82, 0.9].freeze
  SUN = { type: MJLIGHT_DIRECTIONAL, color: [1, 1, 1], intensity: 100_000, cast_shadow: true }.freeze
  SHAPES = [MJGEOM_PLANE, MJGEOM_SPHERE, MJGEOM_CAPSULE, MJGEOM_ELLIPSOID, MJGEOM_CYLINDER, MJGEOM_BOX].freeze

  def initialize(width, height, software: false)
    @width = width
    @height = height
    config = default(:MjrfContextConfig, :mjrf_default_context_config)
    config.graphics_api = MJGRAPHICS_API_VULKAN
    config.software_rendering = software
    @context = MuJoCo.mjrf_create_context(config) or raise 'Vulkan is not available'
    @pixels = FFI::MemoryPointer.new(:uint8, width * height * 3)
    @renderables = {}
    build_scene
  end

  # RGB bytes, rows from top to bottom.
  def draw(scene)
    scene_geoms(scene).each_with_index { |geom, index| place(renderable(index, geom.type), geom) }
    frame = MuJoCo.mjrf_render(@context, request(scene), 1, read_request, 1)
    MuJoCo.mjrf_wait_for_frame(@context, frame)
    @pixels.read_bytes(@pixels.size)
  end

  def close
    @renderables.each_value { |item| MuJoCo.mjrf_destroy_renderable(item) }
    MuJoCo.mjrf_destroy_light(@sun)
    MuJoCo.mjrf_destroy_render_target(@target)
    MuJoCo.mjrf_destroy_scene(@scene)
    MuJoCo.mjrf_destroy_context(@context)
  end

  private

  def default(type, function) = MuJoCo.const_get(type).new.tap { |struct| MuJoCo.public_send(function, struct) }

  def build_scene
    @scene = MuJoCo.mjrf_create_scene(@context, default(:MjrfSceneParams, :mjrf_default_scene_params))
    MuJoCo.mjrf_set_clear_color(@context, BACKGROUND)
    params = default(:MjrfLightParams, :mjrf_default_light_params)
    SUN.each { |name, value| params.public_send(:"#{name}=", value) }
    @sun = MuJoCo.mjrf_create_light(@context, params)
    MuJoCo.mjrf_set_light_pose(@sun, [0, 0, 5], [0.3, 0.5, -1])
    MuJoCo.mjrf_add_scene_light(@scene, @sun)
    @target = MuJoCo.mjrf_create_render_target(@context, target_config)
  end

  def target_config
    default(:MjrfRenderTargetConfig, :mjrf_default_render_target_config).tap do |config|
      config.width = @width
      config.height = @height
      config.color_format = MJPIXEL_FORMAT_RGB8
      config.depth_format = MJPIXEL_FORMAT_DEPTH32F
    end
  end

  # The example draws the primitive shapes only.
  def scene_geoms(scene)
    first = scene[:geoms]
    geoms = Array.new(scene.ngeom) { |index| MjvGeom.new(first + (index * MjvGeom.size)) }
    geoms.select { |geom| SHAPES.include?(geom.type) }
  end

  def renderable(index, shape)
    @renderables[[index, shape]] ||= begin
      params = default(:MjrfRenderableParams, :mjrf_default_renderable_params)
      MuJoCo.mjrf_create_renderable(@context, params).tap do |item|
        MuJoCo.mjrf_set_renderable_geom_mesh(item, shape, 24, 32, 8)
        MuJoCo.mjrf_add_scene_renderable(@scene, item)
      end
    end
  end

  def place(item, geom)
    material = default(:MjrfMaterial, :mjrf_default_material)
    material.color = geom.rgba
    material.metallic = 0
    material.roughness = 0.7
    MuJoCo.mjrf_set_renderable_material(item, material)
    MuJoCo.mjrf_set_renderable_pose(item, geom.pos, geom.mat)
    MuJoCo.mjrf_set_renderable_size(item, geom.size)
  end

  def request(scene)
    default(:MjrfRenderRequest, :mjrf_default_render_request).tap do |request|
      request.scene = @scene
      request.camera = MuJoCo.mjv_average_camera(*scene.camera)
      request.target = @target
      request.viewport.width = @width
      request.viewport.height = @height
      request.headlight = true
      request.headlight_intensity = 60_000
      request.headlight_color = [1, 1, 1]
    end
  end

  def read_request
    default(:MjrfReadRequest, :mjrf_default_read_request).tap do |request|
      request.target = @target
      request.output = @pixels
      request.num_bytes = @pixels.size
    end
  end
end
