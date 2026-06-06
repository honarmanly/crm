require "rails_helper"

RSpec.describe Sales::Money, type: :model do
  describe "#initialize" do
    it "coerces string or numeric amounts into a high-precision BigDecimal" do
      money = described_class.new("150.50", "EUR")
      expect(money.amount).to eq(BigDecimal("150.50"))
      expect(money.currency).to eq("EUR")
    end

    it "defaults to USD if no currency is provided" do
      money = described_class.new(100)
      expect(money.currency).to eq("USD")
    end
  end

  describe "#==" do
    it "returns true if the amount and currency are identical" do
      money_one = described_class.new(500, "USD")
      money_two = described_class.new(500, "USD")
      expect(money_one).to eq(money_two)
    end

    it "returns false if the currency differs" do
      money_one = described_class.new(500, "USD")
      money_two = described_class.new(500, "EUR")
      expect(money_one).not_to eq(money_two)
    end
  end

  describe "#to_s" do
    it "formats the string representation beautifully with two decimal places" do
      money = described_class.new(1250.5, "USD")
      expect(money.to_s).to eq("1250.50 USD")
    end
  end
end