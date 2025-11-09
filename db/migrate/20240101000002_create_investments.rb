# frozen_string_literal: true

class CreateInvestments < ActiveRecord::Migration[7.1]
  def change
    create_table :investments do |t|
      t.references :user, null: false, foreign_key: true
      t.string :name, null: false
      t.decimal :amount, precision: 15, scale: 2, null: false
      t.string :investment_type, null: false

      t.timestamps
    end

    add_index :investments, :investment_type
  end
end

