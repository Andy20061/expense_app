require "rails_helper"

RSpec.describe Society, type: :model do
  it "validates name presence and uniqueness" do
    expect(build(:society, name: "")).not_to be_valid
    create(:society, name: "CS")
    expect(build(:society, name: "CS")).not_to be_valid
  end

  it "validates budget non-negative" do
    expect(build(:society, budget: -1)).not_to be_valid
    expect(build(:society, budget: 0)).to be_valid
  end

  it "destroys dependent users and claims" do
    society = create(:society)
    member  = create(:user, society: society)
    create(:claim, society: society, user: member)
    expect { society.destroy }.to change(User, :count).by(-1).and change(Claim, :count).by(-1)
  end
end