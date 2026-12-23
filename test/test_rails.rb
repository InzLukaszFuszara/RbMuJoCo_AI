# frozen_string_literal: true

require_relative 'test_helper'
require 'open3'
require 'rbconfig'

begin
  require 'rails'
  require 'rack/builder'
  require 'rack/mock_request'
  require 'rails/generators'
rescue LoadError
  # The gem works without Rails, and so do its other tests.
end

# The optional integration with Ruby on Rails.
class TestRails < Minitest::Test
  EXAMPLE = File.expand_path('../examples/rails/config.ru', __dir__)
  LIB = File.expand_path('../lib', __dir__)

  def setup = defined?(Rails::Generators) || skip('Rails is not installed')

  def test_gem_does_not_load_rails
    script = "require 'rb_mujoco'; print [defined?(Rack), defined?(ActiveSupport), defined?(MuJoCo::Viewer)].inspect"
    output, = Open3.capture2e(RbConfig.ruby, "-I#{LIB}", '-e', script)

    assert_equal '[nil, nil, nil]', output
  end

  def test_helper_shows_a_model_from_an_address
    page = get('/pendulum?autoplay=false').body

    assert_includes page, %(<script src="/rb_mujoco/#{MuJoCo::VERSION}/viewer.js" type="module"></script>)
    assert_match %r{<mujoco-viewer [^>]*model="/models/pendulum\.xml" controls="[^"]*"></mujoco-viewer>}, page
    refute_match(/<mujoco-viewer [^>]*autoplay/, page)
  end

  def test_helper_escapes_the_text_of_a_model
    page = get('/xml?balls=2').body

    assert_match(/<mujoco-viewer [^>]*xml="&lt;mujoco&gt;[^<>]*" autoplay=/, page)
  end

  def test_helper_needs_exactly_one_model
    view = Object.new.extend(viewer::Helper)

    assert_raises(ArgumentError) { view.mujoco_viewer }
    assert_raises(ArgumentError) { view.mujoco_viewer('/a.xml', xml: '<mujoco/>') }
  end

  def test_files_of_the_viewer
    { 'viewer.js' => /javascript/, 'mujoco.js' => /javascript/, 'mujoco.wasm' => %r{\Aapplication/wasm} }
      .each do |name, type|
        response = get("/rb_mujoco/#{MuJoCo::VERSION}/#{name}")

        assert_equal 200, response.status
        assert_match type, response['content-type']
        assert_includes response['cache-control'], 'immutable'
        assert_equal File.binread("#{viewer::Assets::ROOT}/#{name}"), response.body
      end
  end

  def test_files_are_compressed
    response = get("/rb_mujoco/#{MuJoCo::VERSION}/mujoco.wasm", 'HTTP_ACCEPT_ENCODING' => 'gzip')

    assert_equal 'gzip', response['content-encoding']
    assert_operator response.body.bytesize, :<, 2_500_000
  end

  def test_other_files_are_not_served
    ['0.0.0/viewer.js', "#{MuJoCo::VERSION}/../assets.rb", "#{MuJoCo::VERSION}/%2e%2e/assets.rb", ''].each do |path|
      env = Rack::MockRequest.env_for('/').merge('PATH_INFO' => "/#{path}")

      assert_equal 404, viewer::Assets.call(env).first, path
    end
  end

  def test_generator_installs_and_removes_the_viewer
    in_application do |directory|
      generate(directory, :invoke)

      assert_includes File.read("#{directory}/config/initializers/rb_mujoco.rb"), 'require "rb_mujoco/rails"'
      assert_includes File.read("#{directory}/config/routes.rb"), 'mount MuJoCo::Viewer::Assets, at: "/rb_mujoco"'

      generate(directory, :revoke)

      refute_path_exists "#{directory}/config/initializers/rb_mujoco.rb"
      refute_includes File.read("#{directory}/config/routes.rb"), 'MuJoCo'
    end
  end

  private

  def app = @@app ||= [Rack::Builder.parse_file(EXAMPLE)].flatten.first # rubocop:disable Style/ClassVars

  def get(path, env = {}) = Rack::MockRequest.new(app).get(path, env)

  def viewer
    app
    MuJoCo::Viewer
  end

  def in_application
    Dir.mktmpdir do |directory|
      FileUtils.mkdir_p("#{directory}/config")
      File.write("#{directory}/config/routes.rb", "Rails.application.routes.draw do\nend\n")
      yield directory
    end
  end

  def generate(directory, behavior)
    require_relative '../lib/generators/rb_mujoco/install/install_generator'
    capture_io { RbMujoco::Generators::InstallGenerator.start([], destination_root: directory, behavior:) }
  end
end
