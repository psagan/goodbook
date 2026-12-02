# frozen_string_literal: true

class CreateReminders < ActiveRecord::Migration[8.1]
  def change
    create_table :reminders do |t|
      t.references :borrowing, null: false, foreign_key: { on_delete: :cascade }, index: false
      t.string :kind, null: false
      t.check_constraint "kind IN ('three_days_before', 'on_due_date')", name: "reminders_kind_check"
      t.datetime :sent_at, null: false
      t.jsonb :payload, null: false

      t.timestamps

      t.index [ :borrowing_id, :kind ], unique: true
    end
  end
end
