require "rails_helper"

RSpec.describe "Claims", type: :request do
  let(:cs)  { create(:society, name: "CS Society") }
  let(:ee)  { create(:society, name: "EE Society") }
  let(:alice) { create(:user, society: cs, role: "officer") }
  let(:bob)   { create(:user, society: cs, role: "member") }
  let(:cara)  { create(:user, society: ee, role: "officer") }

  def login(user)
    post login_path, params: { email: user.email, password: "password123" }
  end

  it "returns 404 when accessing another society's claim" do
    other = create(:claim, society: ee, user: cara)
    login(alice)
    get claim_path(other)
    expect(response).to have_http_status(:not_found)
  end

  it "prevents an officer from approving their own claim" do
    own = create(:claim, society: cs, user: alice)
    login(alice)
    post approve_claim_path(own)
    expect(flash[:alert]).to eq("You cannot approve your own claim.")
    expect(own.reload.status).to eq("submitted")
  end

  it "lets an officer approve a member's claim and deducts budget" do
    claim = create(:claim, society: cs, user: bob, amount: 200)
    login(alice)
    post approve_claim_path(claim)
    expect(claim.reload.status).to eq("approved")
    expect(cs.reload.budget).to eq(BigDecimal("800"))
  end
    # ---- Views ----
  it "renders the index" do
    login(alice)
    get claims_path
    expect(response).to have_http_status(:ok)
  end

  it "renders show" do
    claim = create(:claim, society: cs, user: bob)
    login(alice)
    get claim_path(claim)
    expect(response).to have_http_status(:ok)
  end

  it "renders new" do
    login(bob)
    get new_claim_path
    expect(response).to have_http_status(:ok)
  end

  # ---- Create ----
  it "creates a claim for the current user" do
    login(bob)
    expect {
      post claims_path, params: { claim: { title: "Books", amount: 45, receipt: "REC-1" } }
    }.to change(Claim, :count).by(1)
    expect(Claim.last.user).to eq(bob)
    expect(Claim.last.status).to eq("submitted")
  end

  it "rejects an invalid claim" do
    login(bob)
    expect {
      post claims_path, params: { claim: { title: "", amount: -1 } }
    }.not_to change(Claim, :count)
    expect(response).to have_http_status(:unprocessable_entity)
  end

  # ---- Reject ----
  it "lets an officer reject a submitted claim" do
    claim = create(:claim, society: cs, user: bob)
    login(alice)
    post reject_claim_path(claim)
    expect(claim.reload.status).to eq("rejected")
  end

  it "blocks a member from rejecting" do
    claim = create(:claim, society: cs, user: bob)
    login(bob)
    post reject_claim_path(claim)
    expect(flash[:alert]).to eq("Only officers can reject.")
  end
end