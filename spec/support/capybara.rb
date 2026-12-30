require "capybara/rails"
require "capybara/rspec"
require "capybara/cuprite"

module CapybaraPage
  def page
    Capybara.string(response.body)
  end
end

module CupriteDriver
  SCREEN_SIZE = [ 1400, 1400 ].freeze

  def driven_by_cuprite(**options)
    driven_by :cuprite,
      screen_size: SCREEN_SIZE,
      options: { dockerize: ENV["DOCKER_CONTAINER"].present?, **options }
  end
end

RSpec.configure do |config|
  config.include CupriteDriver, type: :system

  config.before(:each, type: :system) do
    driven_by_cuprite
  end

  config.before(:each, :debug, type: :system) do
    # A separate name keeps Capybara from reusing the headless browser session.
    driven_by_cuprite(name: :cuprite_debug, headless: false)
  end

  config.include CapybaraPage, type: :request
end
