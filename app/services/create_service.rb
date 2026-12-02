# frozen_string_literal: true

class CreateService < ApplicationService
  def initialize(params:)
    @params = params
  end

  def call
    model.create!(params)
  end

  private

  attr_reader :params
end
