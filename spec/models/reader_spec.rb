# frozen_string_literal: true

RSpec.describe Reader do
  subject(:reader) { build(:reader) }

  describe "validation" do
    it { is_expected.to be_valid }

    it_behaves_like "a model with a six digit code", :card_number

    it "requires a unique email" do
      create(:reader, email: "taken@example.com")
      reader.email = "taken@example.com"

      expect(reader).not_to be_valid
      expect(reader.errors[:email]).to include("has already been taken")
    end

    it "rejects invalid email format" do
      reader.email = "not-an-email"

      expect(reader).not_to be_valid
      expect(reader.errors[:email]).to include("is invalid")
    end
  end

  it_behaves_like "a unique database index", { card_number: "900001" }
  it_behaves_like "a unique database index", { email: "taken@example.com" }

  it "normalizes email to lowercase" do
    reader.email = "  Anna@Example.COM  "
    reader.valid?

    expect(reader.email).to eq("anna@example.com")
  end
end
