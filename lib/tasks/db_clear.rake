# frozen_string_literal: true

namespace :db do
  desc "Remove books, readers, borrowings, and reminders. Tables stay."
  task clear: :environment do
    Database::ClearService.call
  end
end
