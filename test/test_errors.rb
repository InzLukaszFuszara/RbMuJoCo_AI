# frozen_string_literal: true

require 'open3'
require_relative 'test_helper'

# Messages, handlers and memory functions.
class TestErrors < MuJoCoTest
  def teardown
    mj.mju_clear_handlers
    super
  end

  def test_log_handler_receives_messages
    messages = []
    mj.mju_set_log_handler(->(message) { messages << [message.level, message.subject] })
    mj.mju_warning('%d contacts', 7)
    message = MjLogMessage.new
    message.level = MJLOG_WARNING
    message.subject = 'manual'
    mj.mju_message(message)
    mj.mj_warning(data, MJWARN_BADQPOS, 1)

    assert_equal [MJLOG_WARNING, '7 contacts'], messages[0]
    assert_equal 'manual', messages[1].last
    assert_equal 1, data.warning[MJWARN_BADQPOS].number
  end

  def test_log_config
    config = mj.mju_get_log_config
    mj.mju_set_log_config(config)

    assert_equal config.to_ptr.read_bytes(MjLogConfig.size), mj.mju_get_log_config.to_ptr.read_bytes(MjLogConfig.size)
    mj.mju_info(0, 'quiet %s', 'message')
  end

  def test_legacy_warning_handler
    messages = []
    mj.mju_user_warning = ->(text) { messages << text }
    mj.mju_warning('careful')

    assert_equal ['careful'], messages
    mj.mju_clear_handlers

    assert_nil mj.mju_user_warning
  end

  def test_error_ends_the_process_like_in_c
    in_tmpdir do |dir|
      code = "require '#{File.expand_path('../lib/rb_mujoco', __dir__)}'; MuJoCo.mju_error('fatal %d', 3); puts :alive"
      output, status = Open3.capture2e(RbConfig.ruby, '-e', code, chdir: dir)

      refute_predicate status, :success?
      assert_match(/fatal 3/, output)
      refute_match(/alive/, output)
      CallLog::CALLED << :mju_error
    end
  end

  def test_memory
    memory = mj.mju_malloc(16)

    refute_nil memory
    mj.mju_free(memory)
  end

  def test_write_log
    in_tmpdir do |dir|
      Dir.chdir(dir) { mj.mju_write_log('NOTE', 'hello') }

      assert_match(/hello/, File.read("#{dir}/MUJOCO_LOG.TXT"))
    end
  end
end
