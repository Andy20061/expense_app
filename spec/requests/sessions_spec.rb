require "rails_helper"

RSpec.describe "Sessions", type: :request do
  let(:society) { create(:society) }
  let(:user)    { create(:user, society: society) }

  it "signs in with valid credentials" do
    post login_path, params: { email: user.email, password: "password123" }
    expect(response).to redirect_to(claims_path)
    expect(session[:user_id]).to eq(user.id)
  end

  it "rejects invalid credentials" do
    post login_path, params: { email: user.email, password: "wrong" }
    expect(response).to have_http_status(:unprocessable_entity)
    expect(session[:user_id]).to be_nil
  end

  it "signs out" do
    post login_path, params: { email: user.email, password: "password123" }
    delete logout_path
    expect(response).to redirect_to(login_path)
    expect(session[:user_id]).to be_nil
  end

  it "redirects to login when not signed in" do
    get claims_path
    expect(response).to redirect_to(login_path)
  end
end