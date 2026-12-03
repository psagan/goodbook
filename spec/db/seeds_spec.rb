# frozen_string_literal: true

RSpec.describe "db/seeds" do
  def seed
    load Rails.root.join("db/seeds.rb")
  end

  it "creates the reader from the README" do
    seed

    expect(Reader.find_by!(card_number: "000456")).to have_attributes(
      name: "Ada Lovelace",
      email: "ada@example.com"
    )
  end

  it "creates enough books for a second page" do
    seed

    serial_numbers = (100_001..100_025).map { |number| format("%06d", number) }

    expect(Book.where(serial_number: serial_numbers).count).to eq(25)
  end

  it "leaves the README book free" do
    seed

    expect(Book.exists?(serial_number: "000123")).to be(false)
  end

  it "can run twice" do
    seed

    expect { seed }.not_to change { [ Book.count, Reader.count ] }
  end
end
