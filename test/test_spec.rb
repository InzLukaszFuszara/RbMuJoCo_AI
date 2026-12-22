# frozen_string_literal: true

require_relative 'test_helper'

# Model editing with mjSpec.
class TestSpec < MuJoCoTest
  # Ruby name and object type of every element.
  ELEMENTS = {
    body: MJOBJ_BODY, geom: MJOBJ_GEOM, joint: MJOBJ_JOINT, site: MJOBJ_SITE, camera: MJOBJ_CAMERA,
    light: MJOBJ_LIGHT, frame: MJOBJ_FRAME, actuator: MJOBJ_ACTUATOR, sensor: MJOBJ_SENSOR, flex: MJOBJ_FLEX,
    pair: MJOBJ_PAIR, equality: MJOBJ_EQUALITY, exclude: MJOBJ_EXCLUDE, tendon: MJOBJ_TENDON,
    numeric: MJOBJ_NUMERIC, text: MJOBJ_TEXT, tuple: MJOBJ_TUPLE, key: MJOBJ_KEY, mesh: MJOBJ_MESH,
    hfield: MJOBJ_HFIELD, skin: MJOBJ_SKIN, texture: MJOBJ_TEXTURE, material: MJOBJ_MATERIAL, plugin: MJOBJ_PLUGIN
  }.freeze
  IN_BODY = %i[body geom joint site camera light].freeze
  WITH_DEFAULT = %i[actuator pair equality tendon mesh texture material].freeze

  def setup
    @spec = mj.mj_make_spec
    @world = mj.mjs_find_body(@spec, 'world')
  end

  attr_reader :world

  def add(name)
    arguments = if IN_BODY.include?(name) || name == :frame then [world, nil]
                elsif WITH_DEFAULT.include?(name) then [spec, nil]
                else [spec]
                end
    mj.public_send(:"mjs_add_#{name}", *arguments)
  end

  def body(name = 'box')
    mj.mjs_add_body(world, nil).tap do |body|
      mj.mjs_set_name(body.element, name)
      mj.mjs_add_geom(body, nil).size = [0.1, 0.1, 0.1]
    end
  end

  def test_elements_can_be_added_and_cast
    ELEMENTS.each do |name, type|
      element = add(name).element

      assert_equal type, element.elemtype, name
      assert_equal add(name).class, mj.public_send(:"mjs_as_#{name}", element).class
      assert_nil mj.mjs_as_body(element) unless name == :body
    end
  end

  def test_element_defaults
    ELEMENTS.each_key do |name|
      next if name == :exclude

      item = MuJoCo.const_get("Mjs#{name.to_s.sub('hfield', 'HField').sub(/\A./, &:upcase)}").new
      mj.public_send(:"mjs_default_#{name}", item)
    end
    geom = MjsGeom.new.tap { |item| mj.mjs_default_geom(item) }

    assert_in_delta 1000, geom.density
    mj.mjs_default_orientation(orientation = MjsOrientation.new)

    assert_equal MJORIENTATION_QUAT, orientation.type
    mj.mjs_default_spec(defaults = MjSpec.new)

    assert_in_delta 0.002, defaults.option.timestep
  end

  def test_build_and_simulate
    box = body
    mj.mjs_add_free_joint(box)
    model = mj.mj_compile(spec, nil)

    assert_equal [7, 6, 2], [model.nq, model.nv, model.nbody]
    mj.mj_delete_model(model)
  end

  def test_names_and_lookup
    box = body
    child = mj.mjs_add_body(box, nil)
    mj.mjs_set_name(child.element, 'child')

    assert_equal 'box', mj.mjs_get_string(mj.mjs_get_name(box.element))
    assert_equal box, mj.mjs_find_body(spec, 'box')
    assert_equal child, mj.mjs_find_child(box, 'child')
    assert_equal box.element, mj.mjs_find_element(spec, MJOBJ_BODY, 'box')
    assert_equal box, mj.mjs_get_parent(child.element)
    assert_equal child.element, mj.mjs_first_child(box, MJOBJ_BODY, 0)
    assert_nil mj.mjs_next_child(box, child.element, 0)
    assert_equal spec, mj.mjs_get_spec(box.element)
    assert_equal spec, mj.mjs_get_origin_spec(box.element)
    refute_nil mj.mjs_get_compiler(box.element)
    assert_kind_of Integer, mj.mjs_get_id(box.element)
  end

  def test_element_iteration
    names = %w[a b].each { |name| body(name) }
    element = mj.mjs_first_element(spec, MJOBJ_BODY)
    found = []
    while element
      found << mj.mjs_get_string(mj.mjs_get_name(element))
      element = mj.mjs_next_element(spec, element)
    end

    assert_equal ['world', *names], found
  end

  def test_frames
    frame = mj.mjs_add_frame(world, nil)
    mj.mjs_set_name(frame.element, 'frame')
    box = body

    assert_equal 0, mj.mjs_set_frame(box.element, frame)
    assert_equal frame, mj.mjs_get_frame(box.element)
    assert_equal frame, mj.mjs_find_frame(spec, 'frame')
    holder = FFI::MemoryPointer.new(:pointer).write_pointer(box)

    assert_kind_of MjsFrame, mj.mjs_body_to_frame(holder)
    assert_nil mj.mjs_find_body(spec, 'box')
  end

  def test_attach_and_find_spec
    child = parse('<mujoco model="child"><worldbody><body name="b"><geom size=".1"/></body></worldbody></mujoco>')
    frame = mj.mjs_add_frame(world, nil)
    attached = mj.mjs_attach(frame.element, mj.mjs_find_body(child, 'b').element, 'left-', '')

    refute_nil attached, mj.mjs_get_error(spec)
    refute_nil mj.mjs_find_body(spec, 'left-b')
    refute_nil mj.mjs_find_spec(spec, 'child')
    mj.mj_delete_spec(child)
  end

  def test_delete_element
    box = body

    assert_equal 0, mj.mjs_delete(spec, box.element)
    assert_nil mj.mjs_find_body(spec, 'box')
  end

  def test_defaults
    main = mj.mjs_get_spec_default(spec)
    child = mj.mjs_add_default(spec, 'red', main)
    child.geom.rgba = [1, 0, 0, 1]

    assert_equal child, mj.mjs_find_default(spec, 'red')
    geom = mj.mjs_add_geom(world, child)

    assert_equal [1, 0, 0, 1], geom.rgba.to_a
    assert_equal child, mj.mjs_get_default(geom.element)
    mj.mjs_set_default(geom.element, main)

    assert_equal main, mj.mjs_get_default(geom.element)
  end

  def test_tendon_wraps
    tendon = mj.mjs_add_tendon(spec, nil)
    site = mj.mjs_add_site(world, nil)
    mj.mjs_set_name(site.element, 'site')
    wraps = [mj.mjs_wrap_site(tendon, 'site'), mj.mjs_wrap_geom(tendon, 'geom', 'site'),
             mj.mjs_wrap_joint(tendon, 'joint', 2.5), mj.mjs_wrap_pulley(tendon, 3.0)]

    assert_equal 4, mj.mjs_get_wrap_num(tendon)
    assert_equal wraps[1], mj.mjs_get_wrap(tendon, 1)
    assert_in_delta 2.5, mj.mjs_get_wrap_coef(wraps[2])
    assert_in_delta 3.0, mj.mjs_get_wrap_divisor(wraps[3])
    assert_equal site.element, mj.mjs_get_wrap_target(wraps[0])
    assert_equal site, mj.mjs_get_wrap_side_site(wraps[1])
  end

  def test_actuator_shortcuts
    actuator = mj.mjs_add_actuator(spec, nil)
    errors = [
      mj.mjs_set_to_motor(actuator), mj.mjs_set_to_position(actuator, 10, [1], nil, nil, 0),
      mj.mjs_set_to_int_velocity(actuator, 10, [1], nil, nil, 0), mj.mjs_set_to_velocity(actuator, 2),
      mj.mjs_set_to_damper(actuator, 2), mj.mjs_set_to_cylinder(actuator, 1, 0, 1, -1),
      mj.mjs_set_to_muscle(actuator, [0.01, 0.04], 0, [0.75, 1.05], -1, 200, 0.5, 1.6, 1.5, 1.3, 1.2),
      mj.mjs_set_to_adhesion(actuator, 1),
      mj.mjs_set_to_dc_motor(actuator, [0.1, 0.1], 1, [0] * 3, [0] * 3, [0] * 2, [0] * 3, [0] * 6, [0] * 6, [0] * 5, 0)
    ]

    assert_equal [nil], errors.map { |error| error.to_s.empty? ? nil : error }.uniq
    responses = [mj.mjs_set_to_orientation(actuator, 10, [1], nil, 0),
                 mj.mjs_set_to_pid(actuator, 10, [1], nil, [0.1], nil, nil, 0, 0)]

    assert(responses.all? { |error| error.nil? || error.is_a?(String) })
  end

  def test_meshes_and_flexes
    mesh = mj.mjs_add_mesh(spec, nil)

    assert_equal 0, mj.mjs_make_mesh(mesh, MJMESH_BUILTIN_SPHERE, [2], 1)
    refute_nil mj.mjs_add_flex_default(spec, nil)
    shape = ['grid', 2, 'full', [3, 3, 1], nil, [0.1] * 3, [1] * 3, 0.01, 1, 0.01, 0, 0, 0, 0,
             [0, 0, 1], nil, nil, nil, nil]

    refute_nil mj.mjs_make_flex(world, 'cloth', *shape), mj.mjs_get_error(spec)
    refute_nil mj.mjs_make_flex_default(world, 'other', *shape, nil), mj.mjs_get_error(spec)
  end

  def test_attribute_vectors
    key = mj.mjs_add_key(spec)
    mj.mjs_set_double(key.qpos, [1, 2, 3], 3)
    size = [0]

    assert_equal [1, 2, 3], mj.mjs_get_double(key.qpos, size).read_array_of_double(size[0])
    text = mj.mjs_add_text(spec)
    mj.mjs_set_string(text.data, 'zażółć')

    assert_equal 'zażółć', mj.mjs_get_string(text.data)
    skin = mj.mjs_add_skin(spec)
    mj.mjs_set_string_vec(skin.bodyname, 'a b')
    mj.mjs_append_string(skin.bodyname, 'c')
    mj.mjs_set_in_string_vec(skin.bodyname, 0, 'z')

    assert_equal %w[z b c], Array.new(3) { |index| mj.mjs_get_in_string_vec(skin.bodyname, index) }
    mj.mjs_append_int_vec(skin.vertid, [0, 1], 2)
    mj.mjs_append_float_vec(skin.vertweight, [0.5, 0.5], 2)
  end

  def test_buffers
    mesh = mj.mjs_add_mesh(spec, nil)
    mj.mjs_set_name(mesh.element, 'tetra')
    mj.mjs_set_float(mesh.uservert, [0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1], 12)
    mj.mjs_set_int(mesh.userface, [0, 2, 1, 0, 1, 3, 0, 3, 2, 1, 2, 3], 12)
    texture = mj.mjs_add_texture(spec, nil)
    mj.mjs_set_name(texture.element, 'pixel')
    texture.type = MJTEXTURE_2D
    texture.width = texture.height = 1
    texture.nchannel = 3
    mj.mjs_set_buffer(texture.data, "\x01\x02\x03", 3)
    geom = mj.mjs_add_geom(world, nil)
    geom.type = MJGEOM_MESH
    mj.mjs_set_string(geom.meshname, 'tetra')
    model = mj.mj_compile(spec, nil) || flunk(mj.mjs_get_error(spec))

    assert_equal [4, 4, 3], [model.nmeshvert, model.nmeshface, model.ntexdata]
    mj.mj_delete_model(model)
  end

  def test_plugin_attributes
    plugin = mj.mjs_add_plugin(spec)

    attributes = mj.mjs_get_plugin_attributes(plugin)

    refute_nil attributes
    mj.mjs_set_plugin_attributes(mj.mjs_add_plugin(spec), attributes)
  end

  def test_user_values
    box = body
    value = FFI::MemoryPointer.from_string('note')
    mj.mjs_set_user_value(box.element, 'key', value)

    assert_equal 'note', mj.mjs_get_user_value(box.element, 'key').read_string
    mj.mjs_delete_user_value(box.element, 'key')

    assert_nil mj.mjs_get_user_value(box.element, 'key')
    cleaned = []
    mj.mjs_set_user_value_with_cleanup(box.element, 'key', value, ->(data) { cleaned << data.read_string })
    mj.mjs_delete_user_value(box.element, 'key')

    assert_equal ['note'], cleaned
  end

  def test_orientation
    orientation = MjsOrientation.new
    mj.mjs_default_orientation(orientation)
    orientation.type = MJORIENTATION_EULER
    orientation.euler = [0, 0, 90]

    assert_nil mj.mjs_resolve_orientation(quat = zeros(4), 1, 'xyz', orientation)
    assert_close [Math.sqrt(0.5), 0, 0, Math.sqrt(0.5)], quat
  end

  def test_spec_utilities
    fixed = body
    sensor = mj.mjs_add_sensor(spec)
    sensor.type = MJSENS_ACCELEROMETER

    assert_equal 3, mj.mjs_sensor_dim(sensor)
    assert_kind_of Integer, mj.mjs_adopt_inertial(fixed, nil)
    mj.mjs_delete(spec, sensor.element)

    assert_operator mj.mjs_dedup_assets(spec), :>=, 0
    assert_operator mj.mjs_discard_visual(spec, nil), :>=, 0
    assert_equal 1, mj.mjs_fuse_static(spec, nil)
  end
end
