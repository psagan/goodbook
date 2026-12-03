# frozen_string_literal: true

require "rails_helper"

RSpec.describe "db:clear" do
  subject(:task) { Rake::Task["db:clear"] }

  before do
    Rails.application.load_tasks
    task.reenable
  end

  it "is registered" do
    expect(Rake::Task.task_defined?("db:clear")).to be(true)
    expect(task.prerequisites).to include("environment")
  end

  it "removes library records" do
    create(:book)
    create(:reader)

    task.invoke

    expect([ Book, Reader, Borrowing, Reminder ].map(&:count)).to all(eq(0))
  end
end
