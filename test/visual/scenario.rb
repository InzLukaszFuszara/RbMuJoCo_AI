# frozen_string_literal: true

require 'fileutils'

# Drives the viewer like a person would and takes a screenshot after every step.
#
# The rules are in VISUAL.md. Screenshots go to test/visual/screens, their descriptions to test/visual/REPORT.md.
class Scenario
  DISPLAY = ':97'
  SCREENS = File.join(__dir__, 'screens')
  ROOT = File.expand_path('../..', __dir__)
  TITLE = 'MuJoCo viewer'
  # Middle of the picture and of the buttons, relative to the window without decorations.
  PICTURE = [320, 240].freeze
  PAUSE = [35, 503].freeze
  RESET = [105, 503].freeze

  def run
    FileUtils.rm_rf(SCREENS)
    FileUtils.mkdir_p(SCREENS)
    with_viewer { steps }
  end

  private

  def steps
    step('start') { sleep 1 }
    step('click_pause') { click(PAUSE) }
    step('left_drag_rotates') { drag(1, [200, 0]) }
    step('right_drag_moves') { drag(3, [0, 80]) }
    step('wheel_up_zooms_in') { 3.times { tool('click', '4') } }
    step('wheel_down_zooms_out') { 6.times { tool('click', '5') } }
    step('key_right_single_steps') { 5.times { key('Right') } }
    step('click_reset') { click(RESET) }
    step('key_space_runs') { key('space') }
    step('key_space_pauses') { key('space') }
    step('key_r_resets') { key('r') }
    step('unknown_key_is_ignored') { key('x') }
  end

  # Performs one mouse or keyboard action and saves what the window shows afterwards.
  def step(name)
    yield
    sleep 0.8
    @count = @count.to_i + 1
    file = File.join(SCREENS, format('%<count>02d_%<name>s.png', count: @count, name:))
    system('import', '-window', @window, '-strip', '-colors', '128', file, exception: true)
    puts file
  end

  def with_viewer
    processes = [spawn('Xvfb', DISPLAY, '-screen', '0', '800x600x24', err: File::NULL)]
    ENV.update('DISPLAY' => DISPLAY, 'GDK_BACKEND' => 'x11', 'GSK_RENDERER' => 'cairo', 'GTK_A11Y' => 'none')
    sleep 1
    processes << spawn('openbox', err: File::NULL)
    processes << spawn({ 'MUJOCO_SOFTWARE_RENDERING' => '1' }, RbConfig.ruby, "-I#{ROOT}/lib",
                       "#{ROOT}/examples/viewer.rb", err: File.join(SCREENS, 'viewer.log'))
    @window = `xdotool search --sync --onlyvisible --name '#{TITLE}'`.lines.first.chomp
    tool('windowactivate', '--sync', @window)
    yield
  ensure
    processes.reverse_each { |pid| stop(pid) }
  end

  def stop(pid)
    Process.kill('TERM', pid)
    Process.wait(pid)
  rescue Errno::ESRCH
    nil
  end

  def tool(*args) = system('xdotool', *args, exception: true)
  def key(name) = tool('key', name)
  def move(position) = tool('mousemove', '--window', @window, *position.map(&:to_s))

  def click(position)
    move(position)
    tool('click', '1')
  end

  def drag(button, offset)
    move(PICTURE)
    tool('mousedown', button.to_s)
    10.times { |index| move(PICTURE.zip(offset).map { |start, length| start + (length * (index + 1) / 10) }) }
    tool('mouseup', button.to_s)
    move(PICTURE)
  end
end

Scenario.new.run if $PROGRAM_NAME == __FILE__
