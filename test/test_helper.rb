# frozen_string_literal: true

require 'minitest/autorun'
require 'tempfile'
require 'tmpdir'
require_relative '../lib/rb_mujoco'
require_relative 'support/call_log'

# Shared fixtures of the unit tests.
class MuJoCoTest < Minitest::Test
  include MuJoCo

  SCENE = File.read(File.join(__dir__, 'fixtures', 'scene.xml'))

  private

  # Short name for the module that holds the bindings.
  def mj = MuJoCo

  def parse(xml = SCENE)
    error = +''
    mj.mj_parse_xml_string(xml, nil, error, 1000) || flunk(error)
  end

  def model = @model ||= mj.mj_compile(spec, nil) || flunk(mj.mjs_get_error(spec))
  def spec = @spec ||= parse
  def data = @data ||= mj.mj_make_data(model).tap { |data| mj.mj_forward(model, data) }

  def id(type, name) = mj.mj_name2id(model, type, name)

  def zeros(size) = Array.new(size, 0.0)

  def assert_close(expected, actual, delta = 1e-9)
    expected = expected.to_a.flatten
    actual = actual.to_a.flatten

    assert_equal expected.size, actual.size
    expected.zip(actual) { |pair| assert_in_delta(*pair, delta) }
  end

  def in_tmpdir(&) = Dir.mktmpdir(&)

  def teardown
    mj.mj_delete_data(@data) if @data
    mj.mj_delete_model(@model) if @model
    mj.mj_delete_spec(@spec) if @spec
  end
end
