# frozen_string_literal: true

# A Rails application in one file that shows the viewer: bundle exec puma examples/rails/config.ru
# In your own application "bin/rails generate rb_mujoco:install" adds the initializer and the route.

$LOAD_PATH.unshift File.expand_path('../../lib', __dir__)

require 'action_controller/railtie'
require 'rb_mujoco/rails'

# Serves the pages and the models from the directory public.
class ExampleApplication < Rails::Application
  config.root = __dir__
  config.load_defaults Rails::VERSION::STRING.to_f
  config.eager_load = false
  config.secret_key_base = 'only for the example'
  config.logger = Logger.new($stderr)
  config.log_level = :warn
  config.hosts.clear
end

ExampleApplication.initialize!

require_relative 'models_controller'

ExampleApplication.routes.draw do
  mount MuJoCo::Viewer::Assets, at: '/rb_mujoco', as: 'rb_mujoco'
  get '/xml', to: 'models#xml'
  get '/:id', to: 'models#show', as: 'model', constraints: { id: Regexp.union(ModelsController::MODELS) }
  root to: redirect('/pendulum')
end

run ExampleApplication
