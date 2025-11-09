# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Simulations", type: :request do
  describe "POST /api/v1/simulations" do
    let(:user) { create(:user) }
    let(:headers) { { "X-User-Id" => user.id.to_s } }
    let(:valid_params) do
      {
        goal: "retirement",
        risk_profile: "moderate"
      }
    end

    # Basic pass-through test - needs expansion
    it "creates a simulation" do
      post "/api/v1/simulations", params: valid_params, headers: headers

      expect(response).to have_http_status(:created)
      json = JSON.parse(response.body)
      expect(json["goal"]).to eq("retirement")
    end

    # TODO: Add more comprehensive tests
    # - Test idempotency with Idempotency-Key header
    # - Test validation errors (missing goal, invalid goal)
    # - Test that CRM sync is enqueued, not called synchronously
    # - Test error response format consistency
    # - Test with multiple investments to verify N+1 is fixed
  end
end

