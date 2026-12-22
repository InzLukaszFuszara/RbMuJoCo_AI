# frozen_string_literal: true

require 'set'

# Remembers which C functions the tests called. `rake test` compares it with the full API.
module CallLog
  FILE = File.expand_path('../../tmp/called_functions.txt', __dir__)
  CALLED = Set.new

  def call(name, *)
    CALLED << name
    super
  end

  def self.save
    FileUtils.mkdir_p(File.dirname(FILE))
    known = File.exist?(FILE) ? File.readlines(FILE, chomp: true) : []
    File.write(FILE, (known | CALLED.map(&:to_s)).sort.join("\n"))
  end
end

MuJoCo::Native.singleton_class.prepend(CallLog)
Minitest.after_run { CallLog.save }
