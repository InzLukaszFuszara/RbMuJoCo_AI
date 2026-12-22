# frozen_string_literal: true

require 'gtk4'
require_relative 'simulation'
require_relative 'vulkan_renderer'

# GTK 4 window: the left button rotates, the right button moves and the wheel zooms the camera.
class ViewerWindow < Gtk::ApplicationWindow
  WIDTH = 640
  HEIGHT = 480
  FRAME = 1.0 / 30
  DRAG_ACTIONS = { 1 => MuJoCo::MJMOUSE_ROTATE_V, 3 => MuJoCo::MJMOUSE_MOVE_V }.freeze
  ZOOM_STEP = 0.05

  def initialize(application, simulation, renderer)
    super(application)
    @simulation = simulation
    @renderer = renderer
    @paused = false
    self.title = 'MuJoCo viewer'
    self.resizable = false
    build_widgets
    connect_mouse
    connect_keyboard
    GLib::Timeout.add((FRAME * 1000).round) { tick }
  end

  private

  def build_widgets
    @picture = Gtk::Picture.new
    @picture.set_size_request(WIDTH, HEIGHT)
    @status = Gtk::Label.new
    @pause = button('Pause') { toggle }
    bar = Gtk::Box.new(:horizontal, 12)
    [@pause, button('Reset') { @simulation.reset }, @status].each { |widget| bar.append(widget) }
    content = Gtk::Box.new(:vertical, 6)
    [@picture, bar].each { |widget| content.append(widget) }
    self.child = content
  end

  # Buttons leave the keyboard focus alone, so the space bar never presses them.
  def button(label, &action)
    Gtk::Button.new(label:).tap do |button|
      button.focusable = false
      button.signal_connect(:clicked, &action)
    end
  end

  def connect_mouse
    DRAG_ACTIONS.each { |button, action| @picture.add_controller(drag(button, action)) }
    scroll = Gtk::EventControllerScroll.new(:vertical)
    scroll.signal_connect(:scroll) do |_, _, steps|
      @simulation.move_camera(MuJoCo::MJMOUSE_ZOOM, 0, -ZOOM_STEP * steps)
      true
    end
    @picture.add_controller(scroll)
  end

  def drag(button, action)
    last = [0, 0]
    Gtk::GestureDrag.new.tap do |gesture|
      gesture.button = button
      gesture.signal_connect(:drag_begin) { last = [0, 0] }
      gesture.signal_connect(:drag_update) do |_, x, y|
        @simulation.move_camera(action, (x - last[0]) / HEIGHT, (y - last[1]) / HEIGHT)
        last = [x, y]
      end
    end
  end

  def connect_keyboard
    keys = Gtk::EventControllerKey.new
    keys.signal_connect(:key_pressed) { |_, key, *| press(key) }
    add_controller(keys)
  end

  # Tells GTK whether the key had a meaning.
  def press(key) # rubocop:disable Naming/PredicateMethod
    case key
    when Gdk::Keyval::KEY_space then toggle
    when Gdk::Keyval::KEY_r then @simulation.reset
    when Gdk::Keyval::KEY_Right then @simulation.advance(FRAME) if @paused
    when Gdk::Keyval::KEY_Escape then close
    else return false
    end
    true
  end

  def toggle
    @paused = !@paused
    @pause.label = @paused ? 'Run' : 'Pause'
  end

  def tick
    @simulation.advance(FRAME) unless @paused
    bytes = GLib::Bytes.new(@renderer.draw(@simulation.updated_scene))
    @picture.paintable = Gdk::MemoryTexture.new(WIDTH, HEIGHT, :r8g8b8, bytes, WIDTH * 3)
    @status.label = format('%<state>s, time %<time>.2f s', state: @paused ? 'Paused' : 'Running',
                                                           time: @simulation.data.time)
    GLib::Source::CONTINUE
  end
end
