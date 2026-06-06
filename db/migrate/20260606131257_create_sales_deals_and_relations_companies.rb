class CreateSalesDealsAndRelationsCompanies < ActiveRecord::Migration[8.1]
  def change
    # 1. Create the Companies table inside the Relations context
    create_table :relations_companies do |t|
      t.string :name, null: false
      t.string :website
      t.timestamps
    end

    # 2. Create the Deals table inside the Sales context
    create_table :sales_deals do |t|
      t.string :title, null: false
      t.integer :stage, default: 0, null: false

      t.decimal :amount, precision: 15, scale: 2, default: 0.0, null: false
      t.string :currency, default: "USD", null: false

      t.references :company, null: false, foreign_key: { to_table: :relations_companies }
      t.datetime :closed_at

      t.timestamps
    end
  end
end
