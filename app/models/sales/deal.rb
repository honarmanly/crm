module Sales
  class Deal < ApplicationRecord
    self.table_name = "sales_deals"

    belongs_to :company, class_name: "Relations::Company"

    enum :stage, { lead: 0, contacted: 1, proposal: 2, won: 3, lost: 4 },
         default: :lead

    composed_of :money, class_name: "Sales::Money",
                mapping: [%w[amount amount], %w[currency currency]]

    # business mutation method
    def transition_to_won!
      unless proposal?
        raise StandardError, "Domain Violation: Cannot win a deal unless it is in the 'proposal' stage. Current stage: #{stage}"
      end

      # Update the attributes safely
      update!(stage: :won, closed_at: Time.current)

      # Broadcast a Domain Event to the rest of the application ecosystem
      ActiveSupport::Notifications.instrument("sales.deal_won", deal: self)
    end
  end
end