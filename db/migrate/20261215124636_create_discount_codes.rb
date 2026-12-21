class CreateDiscountCodes < ActiveRecord::Migration[7.1]
  def change
    create_table :discount_codes do |t|
      t.references :event, null: false, foreign_key: true

      t.string :code, null: false
      t.integer :discount_percentage, null: false
      t.integer :max_uses, null: false
      t.integer :used_count, null: false, default: 0
      t.datetime :expires_at, null: false
      t.boolean :active, null: false, default: true

      t.timestamps
    end

    add_index :discount_codes, [:event_id, :code], unique: true
  end
end
