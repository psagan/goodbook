# frozen_string_literal: true

class Book < ApplicationRecord
  include SixDigitCodeValidatable

  has_many :borrowings, dependent: :restrict_with_error

  validates_six_digit_code :serial_number
  validates :title, :author, presence: true
end
