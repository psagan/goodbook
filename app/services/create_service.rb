# frozen_string_literal: true

class CreateService < ApplicationService
  def initialize(params:)
    @params = params
  end

  def call
    model.create!(custom_payload)
  end

  private

  attr_reader :params

  def custom_payload
    params
  end
end
