# frozen_string_literal: true

module Reminders
  class DeliverService < ApplicationService
    def initialize(borrowing:, kind:)
      @borrowing = borrowing
      @kind = kind.to_s
    end

    def call
      return unless valid?

      deliver
    rescue ActiveRecord::RecordNotUnique
      nil
    end

    private

    attr_reader :borrowing, :kind

    def deliver
      message = ReminderMailer.with(borrowing: open_borrowing).public_send(kind)
      payload = payload_from(message)
      Rails.logger.info("[reminder] #{payload.to_json}")
      message.deliver_now
      open_borrowing.reminders.create!(kind:, sent_at: Time.current, payload:)
    end

    def valid?
      open_borrowing.present? && !already_sent?
    end

    def already_sent?
      open_borrowing.reminders.exists?(kind:)
    end

    def open_borrowing
      @open_borrowing ||= Borrowing.open.includes(:book, :reader).find_by(id: borrowing.id)
    end

    def payload_from(message)
      {
        "to" => message.to.first,
        "subject" => message.subject,
        "body" => message.body.to_s
      }
    end
  end
end
