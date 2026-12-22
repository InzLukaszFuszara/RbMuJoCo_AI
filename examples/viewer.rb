# frozen_string_literal: true

# Shows an MJCF model: ruby -Ilib examples/viewer.rb [model.xml]
# Set MUJOCO_SOFTWARE_RENDERING=1 on a computer without a graphics card.

require_relative 'viewer/window'

path = ARGV.fetch(0) { File.join(__dir__, 'viewer', 'scene.xml') }
software = ENV.key?('MUJOCO_SOFTWARE_RENDERING')
application = Gtk::Application.new('io.github.inzlukaszfuszara.mujoco_viewer', :non_unique)
application.signal_connect(:activate) do |app|
  renderer = VulkanRenderer.new(ViewerWindow::WIDTH, ViewerWindow::HEIGHT, software:)
  ViewerWindow.new(app, Simulation.new(path), renderer).present
end
application.run
