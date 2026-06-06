module Api
  module V1
    class DealsController < ApplicationController
      # POST /api/v1/deals/:id/close
      def close
        # Add the Sales:: namespace here:
        result = Sales::CloseDealService.call(deal_id: params[:id])

        if result.success?
          render json: {
            success: true,
            message: "Deal successfully won and moved to closed stage.",
            data: {
              deal_id: result.deal.id,
              stage: result.deal.stage,
              closed_at: result.deal.closed_at
            }
          }, status: :ok
        else
          render json: {
            success: false,
            error: "Domain Business Rule Violation",
            details: result.error_message
          }, status: :unprocessable_entity
        end
      end
    end
  end
end