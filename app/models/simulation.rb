# frozen_string_literal: true

# Simulation model - stores financial simulation results
# Issues:
# - No validations
# - No database indexes
# - No scopes for common queries
class Simulation < ApplicationRecord
  belongs_to :user

  # TODO: Add validations
  # TODO: Add indexes (see migration file)
  # TODO: Consider adding enum for goal field
end

