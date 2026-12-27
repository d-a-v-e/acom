# frozen_string_literal: true

# db:prepare skips db/cache_schema.rb when cache shares the primary database:
# schema_migrations already exists, so Rails treats cache as initialised.
namespace :db do
  desc "Load the Solid Cache schema if solid_cache_entries is missing"
  task prepare_cache: :environment do
    cache_config = ActiveRecord::Base.configurations.configs_for(env_name: Rails.env, name: "cache")
    next unless cache_config

    ActiveRecord::Tasks::DatabaseTasks.with_temporary_connection(cache_config) do |connection|
      next if connection.table_exists?("solid_cache_entries")

      ActiveRecord::Tasks::DatabaseTasks.load_schema(cache_config)
    end
  end
end

Rake::Task["db:prepare"].enhance do
  Rake::Task["db:prepare_cache"].invoke
end
