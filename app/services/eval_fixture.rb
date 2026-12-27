# frozen_string_literal: true

# Resolves a fixture id to the YAML file the extract and eval tasks score.
class EvalFixture
  def self.path_for(fixture_id)
    id = fixture_id.to_s
    if id.match?(/\Adraft_\d+\z/)
      Rails.root.join("spec/fixtures/evals/entries/#{id}.yml")
    else
      Rails.root.join("spec/fixtures/evals/#{id}.yml")
    end
  end
end
