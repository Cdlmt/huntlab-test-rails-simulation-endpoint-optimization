# frozen_string_literal: true

class CreateSimulations < ActiveRecord::Migration[7.1]
  def change
    create_table :simulations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :goal, null: false
      t.jsonb :input_data, default: {}
      t.jsonb :result_data, default: {}

      t.timestamps
    end

    # TODO: Add missing indexes
    # Common queries:
    # - Simulations by user_id
    # - Recent simulations (created_at)
    # - Simulations by goal
  end
end

