# frozen_string_literal: true

source 'https://rubygems.org'

gemspec

gem 'minitest', '>= 5.27'
gem 'rake', '~> 13.0'
gem 'rdoc', '>= 7.2'
gem 'rubocop', '~> 1.93'
gem 'rubocop-minitest'
gem 'rubocop-rake'

# Tests of the tutorials in a real browser.
gem 'capybara', '~> 3.40', group: :tutorials
gem 'cucumber', '>= 10.2', group: :tutorials
gem 'cuprite', '>= 0.19', group: :tutorials

# The viewer for Ruby on Rails and its example application.
gem 'puma', '>= 6.0', group: :rails
gem 'railties', '>= 7.0', group: :rails
# Windows has no list of time zones, which Rails needs.
gem 'tzinfo-data', group: :rails, platforms: %i[windows jruby]

# The example viewer.
gem 'gtk4', '~> 4.4', group: :viewer
