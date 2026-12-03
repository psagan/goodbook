# frozen_string_literal: true

module Database
  class ClearService < ApplicationService
    TABLES = %i[reminders borrowings books readers].freeze

    def call
      ActiveRecord::Base.connection.truncate_tables(*TABLES)
    end
  end
end
