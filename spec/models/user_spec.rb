# spec/models/user_spec.rb
require "rails_helper"

RSpec.describe User, type: :model do
  let(:society) { create(:society) }

  it "validates email presence and uniqueness" do
    expect(build(:user, society: society)).to be_valid

    expect(build(:user, society: society, email: "")).not_to be_valid

    create(:user, society: society, email: "dup@example.com")
    expect(build(:user, society: society, email: "DUP@example.com")).not_to be_valid
  end

  it "downcases email before saving" do
    u = create(:user, society: society, email: "Mixed@Example.COM")
    expect(u.reload.email).to eq("mixed@example.com")
  end

  it "validates role inclusion" do
    expect(build(:user, society: society, role: "wizard")).not_to be_valid
  end

  describe "role helpers" do
    it("officer? true for officers")  { expect(build(:user, society: society, role: "officer").officer?).to be true }
    it("officer? false for members")  { expect(build(:user, society: society, role: "member").officer?).to be false }
    it("member?  true for members")   { expect(build(:user, society: society, role: "member").member?).to be true }
    it("member?  false for officers") { expect(build(:user, society: society, role: "officer").member?).to be false }
  end
end