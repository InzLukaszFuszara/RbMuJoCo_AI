# frozen_string_literal: true

require 'bundler/gem_tasks'
require 'minitest/test_task'
require 'rdoc/task'
require 'rubocop/rake_task'

MUJOCO_VERSION = '4.2.0'

Encoding.default_external = Encoding::UTF_8

Minitest::TestTask.create(:test) { |task| task.test_globs = ['test/test_*.rb'] }
RuboCop::RakeTask.new

RDoc::Task.new do |task|
  task.main = 'README.md'
  task.rdoc_dir = 'doc'
  task.rdoc_files.include('README.md', 'lib/**/*.rb')
end

# Directory with the mujoco/ headers.
def include_dir = ENV.fetch('MUJOCO_INCLUDE') { abort 'Set MUJOCO_INCLUDE to the include directory of MuJoCo' }

def headers
  require_relative 'tools/header_parser'
  @headers ||= HeaderParser.new(include_dir)
end

desc 'Generate lib/rb_mujoco/generated from the C headers and check the struct layouts'
task :generate do
  require_relative 'tools/generator'
  require_relative 'tools/layout_check'
  Generator.new(headers, MUJOCO_VERSION).write_to('lib/rb_mujoco/generated')
  require_relative 'lib/rb_mujoco'
  LayoutCheck.new(headers, include_dir).run
end

desc 'Write the tables of functions in ROADMAP.md'
task :roadmap do
  require_relative 'tools/roadmap'
  Roadmap.new(headers).write_to('ROADMAP.md')
end

desc 'List the C functions that no test has called yet'
task :coverage do
  require_relative 'lib/rb_mujoco'
  called = File.readlines('tmp/called_functions.txt', chomp: true)
  missing = MuJoCo::Native.signatures.keys.map(&:to_s) - called
  puts "#{MuJoCo::Native.signatures.size - missing.size} of #{MuJoCo::Native.signatures.size} functions tested", missing
  abort unless missing.empty?
end

desc 'Take a screenshot of the viewer after every mouse and keyboard step'
task(:visual) { ruby 'test/visual/scenario.rb' }

namespace :tutorials do
  site = 'tutorials/site'

  desc 'Draw the pictures and build the page with the tutorials in docs'
  task build: %i[pictures page]

  desc 'Draw the pictures for the tutorials'
  task(:pictures) { ruby '-Ilib', 'tutorials/tools/preview.rb' }

  desc 'Build the page without drawing the pictures again'
  task :page do
    sh 'npm ci', chdir: site unless Dir.exist?("#{site}/node_modules")
    sh 'npm run build', chdir: site
  end

  desc 'Carry out every tutorial like a user, in both languages (Cucumber)'
  task(:test) { sh 'cucumber' }

  desc 'Install the libraries and the gem as the first tutorial says, needs the internet'
  task(:install_test) { sh 'cucumber -P --publish-quiet features/instalacja.feature' }
end

namespace :web do
  desc 'Build the viewer for Ruby on Rails in lib/rb_mujoco/rails/public (Node.js 22)'
  task :build do
    sh 'npm ci', chdir: 'web' unless Dir.exist?('web/node_modules')
    sh 'npm run build', chdir: 'web'
  end
end

task default: %i[rubocop test]
