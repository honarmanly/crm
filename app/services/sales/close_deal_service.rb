module Sales
  class CloseDealService
    Result = Struct.new(:success?, :deal, :error_message)

    def self.call(deal_id:)
      deal = Sales::Deal.find_by(id: deal_id)

      ActiveRecord::Base.transaction do
        deal.transition_to_won!
      end

      Result.new(true, deal, nil)
    rescue ActiveRecord::RecordInvalid => e
      Result.new(false, deal, e.record.error_message)
    rescue StandardError => e
      Result.new(false, deal, e.message)
    end

  end
end