# frozen_string_literal: true

require 'fileutils'
require 'open3'
require 'tmpdir'
require 'yaml'
require_relative '../../examples/viewer/simulation'
require_relative '../../examples/viewer/vulkan_renderer'

# Prepares the pictures for the page: the first scene of every tutorial, drawn with the renderer of the example viewer,
# and the pictures that the tutorials create themselves.
class Preview
  WIDTH = 720
  HEIGHT = 405
  IMAGES = File.expand_path('../site/public/images', __dir__)

  def initialize(path)
    @id = File.basename(path, '.yml')
    @tutorial = YAML.load_file(path)
    @files = @tutorial['steps'].select { |step| step['code'] }.group_by { |step| step['file'] || 'main.rb' }
    @files.transform_values! { |steps| steps.map { |step| step['code'] }.join }
  end

  # A model that is wrong on purpose has no picture.
  def create
    return run_tutorial if @tutorial['image']

    model = @files['model.xml']
    save(pixels(model), File.join(IMAGES, "#{@id}.webp")) if model && !model.include?('sise=')
  end

  private

  def run_tutorial
    Dir.mktmpdir do |directory|
      @files.each { |name, content| File.write(File.join(directory, name), content) }
      library = File.expand_path('../../lib', __dir__)
      system({ 'RUBYLIB' => library }, 'ruby', 'main.rb', chdir: directory, exception: true)
      FileUtils.cp(File.join(directory, @tutorial['image']), File.join(IMAGES, "#{@id}-#{@tutorial['image']}"))
    end
  end

  # Plugins are written in Ruby in the tutorial itself, so the model is drawn without them.
  def pixels(xml)
    renderer = VulkanRenderer.new(WIDTH, HEIGHT, software: ENV.key?('MUJOCO_SOFTWARE_RENDERING'))
    Dir.mktmpdir do |directory|
      path = File.join(directory, 'model.xml')
      File.write(path, xml.gsub(%r{<extension>.*</extension>|<plugin [^>]*/>}m, ''))
      renderer.draw(Simulation.new(path).updated_scene)
    end
  ensure
    renderer&.close
  end

  def save(pixels, path)
    command = ['convert', '-size', "#{WIDTH}x#{HEIGHT}", '-depth', '8', 'rgb:-', '-quality', '85', path]
    _, status = Open3.capture2(*command, stdin_data: pixels, binmode: true)
    abort "convert failed for #{path}" unless status.success?
  end
end

Dir[File.expand_path('../content/*.yml', __dir__)].each { |path| Preview.new(path).create }
