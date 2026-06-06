module Sales
  class Money
    attr_reader :amount, :currency

    def initialize(amount, currency = "USD")
      @amount = BigDecimal(amount.to_s)
      @currency = currency || "USD"
    end

    def ==(other)
      other.is_a?(Money) && @amount == other.amount && @currency == other.currency
    end

    def to_s
      "#{'%.2f' % @amount} #{@currency}"
    end
  end
end