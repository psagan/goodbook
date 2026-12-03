# frozen_string_literal: true

class DeleteService < ApplicationService
  def initialize(identifier:)
    @identifier = identifier
  end

  def call
    model.find_by!(lookup_attribute => identifier).destroy!
  end

  private

  attr_reader :identifier

  def lookup_attribute
    :id
  end
end
