# frozen_string_literal: true

class CreateBorrowings < ActiveRecord::Migration[8.1]
  def change
    create_table :borrowings do |t|
      t.references :book, null: false, foreign_key: { on_delete: :restrict }, index: false
      t.references :reader, null: false, foreign_key: { on_delete: :restrict }
      t.datetime :borrowed_at, null: false
      t.date :due_on, null: false
      t.datetime :returned_at

      t.timestamps

      t.index :book_id, unique: true, where: "returned_at IS NULL", name: "borrowings_one_open_per_book"
      t.index [ :book_id, :borrowed_at ]
      t.index :due_on, where: "returned_at IS NULL", name: "index_borrowings_on_open_due_on"
    end
  end
end
