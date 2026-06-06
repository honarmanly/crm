module Relations
  class Company < ApplicationRecord
    self.table_name = "relations_companies"
    has_many :deals, class_name: "Sales::Deal", foreign_key: :company_id
    has_many :interactions, class_name: "Relations::Interaction", foreign_key: :company_id

    enum :status, { prospect: 0, active_partner: 1, churned: 2 },
         default: :prospect

    def upgrade_to_active_partner!
      return if active_partner?
      update!(status: :active_partner)
    end
  end
end