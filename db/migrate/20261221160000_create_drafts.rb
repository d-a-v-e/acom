# frozen_string_literal: true

class CreateDrafts < ActiveRecord::Migration[8.1]
  def change
    create_table :drafts do |t|
      t.string :submitter_name, null: false
      t.date :written_on, null: false
      t.string :source, null: false, default: "journal"
      t.text :body
      t.jsonb :events, null: false, default: []
      t.timestamps
    end
  end
end
