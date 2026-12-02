# frozen_string_literal: true

module SixDigitCodeValidatable
  extend ActiveSupport::Concern

  SIX_DIGIT_FORMAT = /\A\d{6}\z/

  class_methods do
    def validates_six_digit_code(attribute)
      validates attribute,
        presence: true,
        format: { with: SIX_DIGIT_FORMAT },
        uniqueness: true
    end
  end
end
