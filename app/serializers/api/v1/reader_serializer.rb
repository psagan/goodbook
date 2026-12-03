# frozen_string_literal: true

module Api
  module V1
    class ReaderSerializer < ActiveModel::Serializer
      attributes :card_number, :name, :email
    end
  end
end
