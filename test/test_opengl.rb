# frozen_string_literal: true

require_relative 'test_helper'
require_relative 'support/gl_context'

# Classic OpenGL renderer and the UI framework, drawn in memory by OSMesa.
class TestOpenGL < MuJoCoTest
  WIDTH = 320
  HEIGHT = 240

  def setup
    skip 'libOSMesa.so.8 is not installed' unless GLContext.make_current(WIDTH, HEIGHT)
    @context = MjrContext.new
    mj.mjr_default_context(@context)
    mj.mjr_make_context(model, @context, MJFONTSCALE_100)
    mj.mjr_set_buffer(MJFB_OFFSCREEN, @context)
  end

  attr_reader :context

  def teardown
    return unless context

    assert_equal 0, mj.mjr_get_error
    mj.mjr_free_context(context)
    super
  end

  def rect(left, bottom, width, height)
    MjrRect.new.tap do |rect|
      rect.left = left
      rect.bottom = bottom
      rect.width = width
      rect.height = height
    end
  end

  def screen = rect(0, 0, WIDTH, HEIGHT)

  # Pixels of the whole buffer as [red, green, blue] triples.
  def pixels
    memory = FFI::MemoryPointer.new(:uint8, WIDTH * HEIGHT * 3)
    mj.mjr_read_pixels(memory, nil, screen, context)
    memory.read_array_of_uint8(memory.size).each_slice(3).to_a
  end

  def clear = mj.mjr_rectangle(screen, 0, 0, 0, 1)
  def lit = pixels.count { |pixel| pixel.sum.positive? }

  def assert_draws
    clear
    yield

    assert_operator lit, :>, 0
  end

  def test_render_scene
    scene = MjvScene.new.tap { |empty| mj.mjv_default_scene(empty) }
    mj.mjv_make_scene(model, scene, 200)
    camera = MjvCamera.new.tap { |free| mj.mjv_default_free_camera(model, free) }
    option = MjvOption.new.tap { |default| mj.mjv_default_option(default) }
    mj.mjv_update_scene(model, data, option, nil, camera, MJCAT_ALL, scene)
    mj.mjr_render(screen, scene, context)
    mj.mjr_finish

    assert_operator pixels.uniq.size, :>, 50
    mj.mjv_free_scene(scene)
  end

  def test_renderer_info
    info = MjrRendererInfo.new
    mj.mjr_default_renderer_info(info)
    mj.mjr_get_renderer_info(info)

    assert_equal %w[classic opengl], [info.renderer, info.backend]
  end

  def test_rectangle_and_viewport
    clear
    mj.mjr_rectangle(rect(0, 0, 10, 10), 1, 0, 0, 1)

    assert_equal 100, pixels.count([255, 0, 0])
    assert_equal([WIDTH, HEIGHT], mj.mjr_max_viewport(context).then { |view| [view.width, view.height] })
    assert_equal 1, mj.mjr_find_rect(15, 5, 2, [rect(0, 0, 10, 10), rect(10, 0, 10, 10)])
  end

  def test_draw_pixels
    clear
    mj.mjr_draw_pixels([0, 255, 0] * 16, nil, rect(0, 0, 4, 4), context)

    assert_equal 16, pixels.count([0, 255, 0])
  end

  def test_text
    assert_draws { mj.mjr_text(MJFONT_NORMAL, 'Ruby', context, 0.1, 0.1, 1, 1, 1) }
    assert_draws { mj.mjr_overlay(MJFONT_BIG, MJGRID_TOPLEFT, screen, 'Time', '1.0', context) }
    assert_draws { mj.mjr_label(rect(0, 0, 80, 20), MJFONT_NORMAL, 'OK', 0, 0, 1, 1, 1, 1, 1, context) }
    mj.mjr_change_font(MJFONTSCALE_150, context)

    assert_equal MJFONTSCALE_150, context.fontScale
  end

  def test_figure
    figure = MjvFigure.new.tap { |empty| mj.mjv_default_figure(empty) }
    figure.linepnt[0] = 2
    figure.linedata.replace([0, 0, 1, 1])
    assert_draws { mj.mjr_figure(rect(0, 0, 200, 200), figure, context) }
  end

  def test_buffers
    mj.mjr_add_aux(0, 32, 32, 0, context)
    mj.mjr_set_aux(0, context)
    mj.mjr_rectangle(rect(0, 0, 32, 32), 0, 0, 1, 1)
    mj.mjr_set_buffer(MJFB_OFFSCREEN, context)
    clear
    mj.mjr_blit_aux(0, rect(0, 0, 32, 32), 0, 0, context)
    mj.mjr_set_buffer(MJFB_OFFSCREEN, context)

    assert_equal 1024, pixels.count([0, 0, 255])
    mj.mjr_blit_buffer(rect(0, 0, 32, 32), rect(0, 0, 32, 32), 1, 0, context)
    mj.mjr_restore_buffer(context)
    mj.mjr_resize_offscreen(400, 300, context)

    assert_equal [400, 300], [context.offWidth, context.offHeight]
  end

  def test_uploads
    mj.mjr_upload_texture(model, context, 0)
    mj.mjr_upload_mesh(model, context, 0)
    mj.mjr_upload_hfield(model, context, 0)

    assert_equal 0, mj.mjr_get_error
  end

  # Definition of one interface item.
  def definition(type, name, other = '', data: nil)
    MjuiDef.new.tap do |item|
      item.type = type
      item.name = name
      item.state = 1
      item.other = other
      item.pdata = data
    end
  end

  def test_user_interface
    paused = FFI::MemoryPointer.new(:int)
    panel = MjUI.new
    panel.spacing = mj.mjui_theme_spacing(0)
    panel.color = mj.mjui_theme_color(0)
    panel.rectid = 1
    panel.auxid = 1
    mj.mjui_add(panel, [definition(MJITEM_SECTION, 'Simulation'), definition(MJITEM_CHECKINT, 'Pause', data: paused),
                        definition(MJITEM_END, '')])
    mj.mjui_add_to_section(panel, 0, [definition(MJITEM_BUTTON, 'Reset'), definition(MJITEM_END, '')])

    assert_equal [1, 2], [panel.nsect, panel.sect[0].nitem]
    panel.sect[0].state = 1
    mj.mjui_resize(panel, context)
    mj.mjr_add_aux(1, panel.width, panel.maxheight, 0, context)
    state = ui_state(panel)
    mj.mjui_update(-1, -1, panel, state, context)
    mj.mjr_set_buffer(MJFB_OFFSCREEN, context)
    assert_draws { mj.mjui_render(panel, state, context) }
    click(panel, state, panel.sect[0].item[0].rect)

    assert_equal 1, paused.read_int
  end

  def ui_state(panel)
    MjuiState.new.tap do |state|
      state.nrect = 2
      state.rect[0] = screen
      state.rect[1] = rect(0, 0, panel.width, HEIGHT)
    end
  end

  # Presses the left button in the middle of +target+, which is relative to the interface.
  def click(panel, state, target)
    state.type = MJEVENT_PRESS
    state.button = MJBUTTON_LEFT
    state.left = 1
    state.x = target.left + (target.width / 2)
    state.y = HEIGHT - panel.height + target.bottom + (target.height / 2)
    state.mouserect = state.dragrect = 1
    mj.mjui_event(panel, state, context)
  end
end
