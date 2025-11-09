# frozen_string_literal: true

# CrmClient - Syncs simulation data to Salesforce CRM
# Issues:
# - No timeout configuration
# - No retry logic
# - Blocking call
# - Poor error handling
class CrmClient
  CRM_API_URL = ENV.fetch("CRM_API_URL", "https://crm.climb-app.example.com/api/simulations")

  def self.post_simulation(simulation)
    # No timeout - can hang indefinitely
    response = HTTParty.post(
      CRM_API_URL,
      body: {
        user_id: simulation.user_id,
        goal: simulation.goal,
        projected_savings: simulation.result_data["projected_savings"],
        created_at: simulation.created_at
      }.to_json,
      headers: {
        "Content-Type" => "application/json",
        "Authorization" => "Bearer #{ENV['CRM_API_KEY']}"
      }
    )

    # No error handling
    response.success?
  end
end

