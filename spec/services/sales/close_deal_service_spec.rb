require "rails_helper"

RSpec.describe Sales::CloseDealService do
  let(:company) { Relations::Company.create!(name: "LexCorp") }

  describe ".call" do
    context "with a valid proposal deal" do
      let!(:deal) do
        Sales::Deal.create!(
          title: "Kryptonite Supply",
          company: company,
          stage: :proposal,
          money: Sales::Money.new(250_000, "USD")
        )
      end

      it "returns a successful result and commits state changes" do
        result = described_class.call(deal_id: deal.id)

        expect(result.success?).to be true
        expect(result.deal.reload.stage).to eq("won")
      end

      it "seamlessly triggers a cross-context event logging an interaction record" do
        expect {
          described_class.call(deal_id: deal.id)
        }.to change { Relations::Interaction.count }.by(1)

        last_interaction = Relations::Interaction.last
        expect(last_interaction.company_id).to eq(company.id)
        expect(last_interaction.title).to eq("System Milestone: Deal won")
      end

      it "automatically upgrades the associated company lifecycle status to active_partner" do
        # Verify the setup starts as a prospect
        expect(company.status).to eq("prospect")

        expect {
          described_class.call(deal_id: deal.id)
        }.to change { company.reload.status }.from("prospect").to("active_partner")
      end
    end

    context "with an invalid deal stage" do
      let!(:deal) do
        Sales::Deal.create!(
          title: "Cold Call Pitch",
          company: company,
          stage: :lead,
          money: Sales::Money.new(10_000, "USD")
        )
      end

      it "fails gracefully, captures the error, and logs no cross-context interactions" do
        result = nil

        expect {
          result = described_class.call(deal_id: deal.id)
        }.not_to change { Relations::Interaction.count }

        expect(result.success?).to be false
        expect(result.error_message).to include("Domain Violation")
        expect(deal.reload.stage).to eq("lead")
      end
    end
  end
end