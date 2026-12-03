# frozen_string_literal: true

class ReminderMailer < ApplicationMailer
  default from: "library@goodbook.test"

  def three_days_before
    remind(%(Return "#{book.title}" by #{borrowing.due_on}))
  end

  def on_due_date
    remind(%("#{book.title}" is due on #{borrowing.due_on}))
  end

  private

  def remind(subject)
    mail(to: reader.email, subject:, template_name: "reminder")
  end

  def borrowing
    @borrowing ||= params.fetch(:borrowing)
  end

  def book
    @book ||= borrowing.book
  end

  def reader
    @reader ||= borrowing.reader
  end
end
