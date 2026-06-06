module Relations
  class Interaction < ApplicationRecord
    self.table_name = "relations_interactions"
    belongs_to :company, class_name: "Relations::Company"
  end
end
