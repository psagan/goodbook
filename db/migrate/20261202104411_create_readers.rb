# frozen_string_literal: true

class CreateReaders < ActiveRecord::Migration[8.1]
  def change
    create_table :readers do |t|
      t.string :card_number, null: false, limit: 6
      t.string :name, null: false
      t.string :email, null: false

      t.timestamps

      t.index :card_number, unique: true
      t.index :email, unique: true
    end
  end
end
