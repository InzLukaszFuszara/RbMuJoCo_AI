# frozen_string_literal: true

require 'json'
require 'rack/builder'

# Runs the example Rails application and reads the state of its viewer.
module RailsPage
  EXAMPLE = File.expand_path('../../examples/rails', __dir__)
  VIEWER = "document.querySelector('mujoco-viewer')"

  # Address of the application, which starts when the first scenario needs it.
  def self.address
    @address ||= begin
      app = [Rack::Builder.parse_file("#{EXAMPLE}/config.ru")].flatten.first
      server = Capybara::Server.new(app).boot
      "http://#{server.host}:#{server.port}"
    end
  end

  def open_viewer(path, **options)
    visit "#{RailsPage.address}/#{path}?#{URI.encode_www_form(lang: 'pl', **options)}"
    wait_for_viewer
  end

  def wait_for_viewer
    assert_selector 'mujoco-viewer[state=ready], mujoco-viewer[state=error]', wait: 30
  end

  # Value of a JavaScript expression in which +viewer+ is the element of the page.
  def viewer(expression) = page.evaluate_script("((viewer) => #{expression})(#{VIEWER})")

  def simulated_time = viewer('viewer.data.time')

  def wait_until(seconds = 20)
    finish = Process.clock_gettime(Process::CLOCK_MONOTONIC) + seconds
    until yield
      flunk 'The expected state did not come' if Process.clock_gettime(Process::CLOCK_MONOTONIC) > finish
      sleep 0.1
    end
  end

  def mouse = page.driver.browser.mouse

  # Center of the viewer in the window.
  def center
    viewer('(({ x, y, width, height }) => [x + width / 2, y + height / 2])(viewer.getBoundingClientRect())')
  end

  def drag(button)
    x, y = center
    mouse.move(x:, y:).down(button:)
    mouse.move(x: x + 120, y: y - 40, steps: 5).up(button:)
  end

  # Center of a button inside the shadow of the viewer, where Capybara does not look.
  def click_in_viewer(text)
    button = "[...viewer.shadowRoot.querySelectorAll('button')].find((button) => button.textContent === '#{text}')"
    x, y = viewer("(({ x, y, width, height }) => [x + width / 2, y + height / 2])(#{button}.getBoundingClientRect())")
    mouse.click(x:, y:)
  end
end
World(RailsPage)
