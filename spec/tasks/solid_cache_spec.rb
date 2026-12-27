# frozen_string_literal: true

require "rails_helper"
require "rake"

RSpec.describe "db:prepare_cache" do
  self.use_transactional_tests = false

  before(:all) do
    Rails.application.load_tasks
  end

  it "creates solid_cache_entries when the cache database is missing that table" do
    connection = ActiveRecord::Base.connection
    connection.drop_table :solid_cache_entries, if_exists: true

    cache_config = ActiveRecord::DatabaseConfigurations::HashConfig.new(
      "test",
      "cache",
      ActiveRecord::Base.connection_db_config.configuration_hash
    )
    allow(ActiveRecord::Base.configurations).to receive(:configs_for)
      .with(env_name: "test", name: "cache")
      .and_return(cache_config)

    Rake::Task["db:prepare_cache"].reenable
    Rake::Task["db:prepare_cache"].invoke

    expect(ActiveRecord::Base.connection.table_exists?(:solid_cache_entries)).to be(true)
  ensure
    ActiveRecord::Base.connection.drop_table :solid_cache_entries, if_exists: true
  end
end
