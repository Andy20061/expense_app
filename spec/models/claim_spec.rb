require "rails_helper"

RSpec.describe Claim, type: :model do
  let(:society) { create(:society, budget: 1000) }
  let(:member)  { create(:user, society: society, role: "member") }
  let(:claim)   { create(:claim, society: society, user: member, amount: 200) }

  describe "budget deduction" do
    it "deducts budget exactly once on approval" do
      claim.update!(status: "approved")
      society.reload
      expect(society.budget).to eq(BigDecimal("800"))
    end

    it "does not deduct on any other transition" do
      claim.update!(status: "rejected")
      society.reload
      expect(society.budget).to eq(BigDecimal("1000"))
    end
  end

  describe "approved lock" do
    before { claim.update!(status: "approved") }

    it "blocks title edits" do
      expect(claim.update(title: "New")).to be false
      expect(claim.errors[:base]).to include("Approved claims are locked.")
    end

    it "blocks status changes away from approved" do
      expect(claim.update(status: "rejected")).to be false
    end
  end

  describe "budget sufficiency" do
    it "refuses approval when amount exceeds budget" do
      big = create(:claim, society: society, user: member, amount: 5000)
      expect(big.update(status: "approved")).to be false
      expect(big.errors[:base]).to include("Insufficient budget.")
      expect(society.reload.budget).to eq(BigDecimal("1000"))
    end
  end
end
