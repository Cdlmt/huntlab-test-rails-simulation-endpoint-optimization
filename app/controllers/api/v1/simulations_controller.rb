# frozen_string_literal: true

module Api
  module V1
    # SimulationsController - Creates financial simulations for users
    # Current issues:
    # - Fat controller with business logic inline
    # - N+1 query on user investments
    # - Synchronous CRM call blocks response
    # - No idempotency support
    # - Poor error handling
    class SimulationsController < ApplicationController
      def create
        # Inline validation (should be in model)
        if params[:goal].blank?
          return render json: { error: "Goal is required" }, status: 400
        end

        # N+1 query problem - investments loaded one by one in calculation
        user = current_user
        
        # Business logic in controller (should be extracted)
        total_investment_value = 0
        user.investments.each do |investment|
          total_investment_value += investment.amount
        end
        
        projected_savings = case params[:goal]
        when "retirement"
          total_investment_value * 1.5
        when "real_estate"
          total_investment_value * 1.3
        when "education"
          total_investment_value * 1.2
        else
          total_investment_value * 1.1
        end
        
        tax_reduction = projected_savings * 0.15
        
        # Create simulation (no validations in model)
        simulation = Simulation.new(
          user: user,
          goal: params[:goal],
          input_data: {
            current_investments: total_investment_value,
            risk_profile: params[:risk_profile] || "moderate"
          },
          result_data: {
            projected_savings: projected_savings,
            tax_reduction: tax_reduction,
            recommendation: "Optimize your portfolio for #{params[:goal]}"
          }
        )
        
        if simulation.save
          # Blocking synchronous call to external CRM API
          begin
            CrmClient.post_simulation(simulation)
          rescue => e
            # Swallow errors silently - problematic!
            Rails.logger.error("CRM sync failed: #{e.message}")
          end
          
          render json: {
            id: simulation.id,
            goal: simulation.goal,
            projected_savings: projected_savings,
            tax_reduction: tax_reduction
          }, status: 201
        else
          render json: { error: "Failed to create simulation" }, status: 422
        end
      end

      private

      # Simplified auth - in real app would use JWT/session
      def current_user
        @current_user ||= User.find_by(id: request.headers["X-User-Id"]) || User.first
      end
    end
  end
end

