class CreateRelationsInteractions < ActiveRecord::Migration[8.1]
  def change
    create_table :relations_interactions do |t|
      t.references :company, null: false, foreign_key: { to_table: :relations_companies }
      t.string :title, null: false
      t.text :body
      t.timestamps
    end
  end
end
