# spec/requests/api/v1/deals_spec.rb
require "rails_helper"

RSpec.describe "API::V1::Deals", type: :request do
  let(:company) { Relations::Company.create!(name: "Stark Industries", status: :prospect) }

  describe "POST /api/v1/deals/:id/close" do
    context "when the domain operation is valid" do
      let!(:deal) do
        Sales::Deal.create!(
          title: "Arc Reactor Supply Chain",
          company: company,
          stage: :proposal,
          money: Sales::Money.new(500_000, "USD")
        )
      end

      it "returns a 200 OK with the updated payload and upgrades the company" do
        post "/api/v1/deals/#{deal.id}/close"

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)
        expect(json_response["success"]).to be true
        expect(json_response["data"]["stage"]).to eq("won")

        # Verify side effect across contexts remains visible to the API client
        expect(company.reload.status).to eq("active_partner")
      end
    end

    context "when the domain operation fails an invariant check" do
      let!(:deal) do
        Sales::Deal.create!(
          title: "Cold Initial Lead",
          company: company,
          stage: :lead,
          money: Sales::Money.new(1_000, "USD")
        )
      end

      it "returns a 422 Unprocessable Entity and keeps company as prospect" do
        post "/api/v1/deals/#{deal.id}/close"

        expect(response).to have_http_status(:unprocessable_entity)

        json_response = JSON.parse(response.body)
        expect(json_response["success"]).to be false
        expect(json_response["details"]).to include("Domain Violation")

        expect(company.reload.status).to eq("prospect")
      end
    end
  end
end