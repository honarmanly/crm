require "rails_helper"

RSpec.describe Sales::Deal, type: :model do
  let(:company) { Relations::Company.create!(name: "Wayne Enterprises") }

  describe "#transition_to_won!" do
    context "when the deal is in the proposal stage" do
      it "successfully updates the stage to won and sets closed_at" do
        deal = described_class.create!(
          title: "Satellite Defense Contract",
          company: company,
          stage: :proposal,
          money: Sales::Money.new(100_000)
        )

        expect { deal.transition_to_won! }.to change { deal.stage }.from("proposal").to("won")
        expect(deal.closed_at).to be_present
      end
    end

    context "when the deal is in an invalid stage (e.g., lead)" do
      it "raises a domain violation error and blocks the update" do
        deal = described_class.create!(
          title: "Early Stage Pitch",
          company: company,
          stage: :lead,
          money: Sales::Money.new(5_000)
        )

        expect { deal.transition_to_won! }.to raise_error(StandardError, /Domain Violation/)
        expect(deal.reload.stage).to eq("lead")
      end
    end
  end
end