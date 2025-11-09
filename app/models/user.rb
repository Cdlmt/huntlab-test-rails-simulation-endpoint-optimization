# frozen_string_literal: true

class User < ApplicationRecord
  has_many :investments, dependent: :destroy
  has_many :simulations, dependent: :destroy

  validates :email, presence: true, uniqueness: true
  validates :name, presence: true
end

