# frozen_string_literal: true

require 'capybara/cucumber'
require 'capybara/cuprite'
require 'minitest'
require 'minitest/assertions'
require 'tmpdir'
require_relative 'tutorial_page'
require_relative 'workshop'

# Set BROWSER_PATH when Chrome or Chromium is in an unusual place.
Capybara.register_driver(:chrome) do |app|
  path = ENV.fetch('BROWSER_PATH', nil)
  Capybara::Cuprite::Driver.new(app, browser_path: path, headless: true, window_size: [1280, 900],
                                     process_timeout: 30, timeout: 30,
                                     # The second option lets Chrome draw 3D scenes without a graphics card.
                                     browser_options: { 'no-sandbox' => nil, 'enable-unsafe-swiftshader' => nil })
end
Capybara.default_driver = :chrome
Capybara.run_server = false
Capybara.enable_aria_label = true

World(Minitest::Assertions, TutorialPage, Workshop)

# Minitest assertions count themselves.
module AssertionCounter
  attr_writer :assertions

  def assertions = @assertions ||= 0
end
World(AssertionCounter)

Before { page.current_window.resize_to(1280, 900) }

After do
  page.execute_script('try { localStorage.clear() } catch {}')
  remove_workshop
end

# In Windows a browser that is still running keeps the terminal busy after the tests.
AfterAll { Capybara.current_session.driver.quit }

# Screenshots for the visual test, one after every mouse and keyboard step.
SCREENS = File.expand_path('../screens', __dir__)

Before('@wizualny') do |scenario|
  @steps = scenario.test_steps.map(&:text).grep_v(/hook/i)
  @screens = scenario.location.file.include?('rails') ? "#{SCREENS}/rails" : SCREENS
  FileUtils.mkdir_p(@screens)
  FileUtils.rm_f(Dir["#{@screens}/*.png"])
end

AfterStep('@wizualny') do
  @step = (@step || 0) + 1
  sleep 0.3
  name = @steps[@step - 1].unicode_normalize(:nfd).tr('łŁ', 'lL').gsub(/\p{Mn}/, '').downcase.gsub(/[^a-z0-9]+/, '_')
  # Only the visible part of the page, also after scrolling.
  image = page.driver.browser.page.command('Page.captureScreenshot', format: 'png')['data']
  file = format('%<step>02d_%<name>s.png', step: @step, name: name.delete_suffix('_'))
  File.binwrite(File.join(@screens, file), image.unpack1('m'))
end
