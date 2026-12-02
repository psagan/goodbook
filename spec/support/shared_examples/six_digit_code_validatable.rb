# frozen_string_literal: true

RSpec.shared_examples "a model with a six digit code" do |code_attribute|
  let(:record_factory) { described_class.model_name.param_key.to_sym }
  let(:invalid_six_digit_code) { "12" }
  let(:taken_six_digit_code) { "900001" }

  it "requires #{code_attribute}" do
    subject.public_send(:"#{code_attribute}=", nil)

    expect(subject).not_to be_valid
    expect(subject.errors[code_attribute]).to include("can't be blank")
  end

  it "requires a six-digit #{code_attribute}" do
    subject.public_send(:"#{code_attribute}=", invalid_six_digit_code)

    expect(subject).not_to be_valid
    expect(subject.errors[code_attribute]).to include("is invalid")
  end

  it "requires a unique #{code_attribute}" do
    create(record_factory, code_attribute => taken_six_digit_code)
    subject.public_send(:"#{code_attribute}=", taken_six_digit_code)

    expect(subject).not_to be_valid
    expect(subject.errors[code_attribute]).to include("has already been taken")
  end
end
