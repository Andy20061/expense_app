# spec/rails_helper.rb
# This file is copied to spec/ when you run 'rails generate rspec:install'
require 'spec_helper'
ENV['RAILS_ENV'] ||= 'test'
require_relative '../config/environment'

abort("The Rails environment is running in production mode!") if Rails.env.production?

require 'rspec/rails'
require 'factory_bot_rails'          # ← ADD: makes FactoryBot::Syntax::Methods available
         # ← ADD: if you installed shoulda-matchers in the Gemfile

# Support files (optional — enables custom matchers in spec/support/)
# Rails.root.glob('spec/support/**/*.rb').sort_by(&:to_s).each { |f| require f }

begin
  ActiveRecord::Migration.maintain_test_schema!
rescue ActiveRecord::PendingMigrationError => e
  abort e.to_s.strip
end

RSpec.configure do |config|
  # --- Fixtures & transactions ---
  config.fixture_paths = [Rails.root.join('spec/fixtures')]
  config.use_transactional_fixtures = true

  # --- Type inference (so spec/models → type: :model, etc.) ---
  config.infer_spec_type_from_file_location!

  # --- Backtrace filtering ---
  config.filter_rails_from_backtrace!

  # --- FactoryBot: lets you call create(:user) without the FactoryBot prefix ---
  config.include FactoryBot::Syntax::Methods
end

# --- shoulda-matchers config (safe even if the gem is absent) ---
if defined?(Shoulda::Matchers)
  Shoulda::Matchers.configure do |config|
    config.integrate do |with|
      with.test_framework :rspec
      with.library :rails
    end
  end
end
