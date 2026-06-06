module Sales
  class DealsController < ApplicationController
    protect_from_forgery with: :null_session

    def close
      result = CloseDealService.call(deal_id: params[:id])

      if result.success?
        render json: {
          message: 'Deal closed successfully',
          deal: result.deal }, status: :ok
      else
        render json: {
          error: result.error_message
        }, status: :unprocessable_entity
      end
    end
  end
end