class AddStatusToRelationsCompanies < ActiveRecord::Migration[8.1]
  def change
    add_column :relations_companies, :status, :integer, null: false, default: 0
  end
end
