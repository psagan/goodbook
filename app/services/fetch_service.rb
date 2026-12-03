# frozen_string_literal: true

class FetchService < ApplicationService
  def initialize(identifier: nil, selects: nil, params: {})
    @identifier = identifier
    @selects = selects
    @params = params
  end

  def call
    identifier.nil? ? records : find_record
  end

  private

  attr_reader :identifier, :query, :selects, :params

  def base
    model
  end

  def records
    @query = base.all
    apply_selects
    query
  end

  def find_record
    records.find_by!(lookup_attribute => identifier)
  end

  def lookup_attribute
    :id
  end

  def apply_selects
    Array(selects).each do |name|
      method_name = "select_#{name}"
      send(method_name) if respond_to?(method_name, true)
    end
  end
end
