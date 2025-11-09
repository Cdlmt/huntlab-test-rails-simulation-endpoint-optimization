# frozen_string_literal: true

class Investment < ApplicationRecord
  belongs_to :user

  validates :name, presence: true
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :investment_type, presence: true
end

