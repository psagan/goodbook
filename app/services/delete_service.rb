# frozen_string_literal: true

class DeleteService < ApplicationService
  def initialize(serial_number:)
    @serial_number = serial_number
  end

  def call
    model.find_by!(serial_number:).destroy!
  end

  private

  attr_reader :serial_number
end
