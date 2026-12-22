# frozen_string_literal: true

require 'fileutils'
require 'open3'

# An empty directory in which the user types and runs the programs.
module Workshop
  # Programs see the gem from this repository, but nothing from the bundle of the tests.
  LIBRARY = { 'RUBYLIB' => File.expand_path('../../lib', __dir__) }.freeze

  def workshop = @workshop ||= Dir.mktmpdir('tutorial')
  def home = @home ||= Dir.mktmpdir('home')

  def write_files(files)
    files.each { |name, content| File.write(File.join(workshop, name), content) }
  end

  # Runs a command from the page and returns what it printed.
  def run_command(command)
    output, errors, status = Bundler.with_unbundled_env do
      Open3.capture3(environment, 'bash', '-c', command, chdir: workshop)
    end

    assert_predicate status, :success?, "#{command}\n#{output}#{errors}"
    assert_empty errors
    # Ruby for Windows ends lines with CR LF, which Ruby on Linux keeps when it runs the programs in Wine.
    output.gsub("\r\n", "\n")
  end

  # Installation leaves its own environment, other tutorials use the one of the tests.
  # TUTORIAL_RUBY_DIR is the directory of the +ruby+ that runs the programs, when it is not the one that runs Cucumber.
  def environment
    return @installed if @installed

    path = [ENV.fetch('TUTORIAL_RUBY_DIR', nil), ENV.fetch('PATH')].compact.join(File::PATH_SEPARATOR)
    LIBRARY.merge('PATH' => path)
  end

  # Makes git clone the version under test instead of the one on GitHub.
  LOCAL_CLONE = {
    'GIT_CONFIG_COUNT' => '1',
    'GIT_CONFIG_KEY_0' => "url.#{TutorialPage::ROOT}.insteadOf",
    'GIT_CONFIG_VALUE_0' => 'https://github.com/InzLukaszFuszara/RbMuJoCo_AI.git'
  }.freeze

  # Runs the commands like in one terminal opened in the home directory and remembers the variables they exported.
  def install(commands)
    script = commands.lines.grep_v(/\Asudo /).join
    clean = { 'HOME' => home, 'MUJOCO_LIB' => nil, 'MUJOCO_FILAMENT_LIB' => nil, 'RUBYLIB' => nil, 'GEM_HOME' => nil }
    output, status = Bundler.with_unbundled_env do
      Open3.capture2e(clean.merge(LOCAL_CLONE), 'bash', '-e', '-c', "#{script}\nenv -0 > \"$HOME/variables\"",
                      chdir: home)
    end

    assert_predicate status, :success?, output
    exported = File.read(File.join(home, 'variables')).split("\0").to_h { |line| line.split('=', 2) }
    @installed = clean.merge(exported.slice('MUJOCO_LIB', 'MUJOCO_FILAMENT_LIB'))
  end

  # Mean difference of two pictures, from 0 (the same) to 1.
  def picture_difference(one, other)
    _, result, = Open3.capture3('compare', '-metric', 'MAE', one, other, 'null:')
    result[/\((.+)\)/, 1].to_f
  end

  def remove_workshop = FileUtils.rm_rf([@workshop, @home].compact)
end
