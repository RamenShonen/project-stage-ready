require "rails_helper"

RSpec.describe "Sign-in", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:password) { "synthetic-test-password" }
  let!(:user) { User.create!(email: "pm@example.test", password: password) }

  it "requires sign-in for the production house list" do
    get root_path

    expect(response).to redirect_to(new_session_path)
  end

  it "signs in with a normalized email and signs out" do
    post session_path, params: { login: { email: " PM@EXAMPLE.TEST ", password: password } }
    expect(response).to redirect_to(root_path)

    follow_redirect!
    expect(response.body).to include("Your production houses")

    delete session_path
    expect(response).to redirect_to(new_session_path)

    get root_path
    expect(response).to redirect_to(new_session_path)
  end

  it "rejects incorrect credentials" do
    post session_path, params: { login: { email: user.email, password: "incorrect" } }
    expect(response).to have_http_status(422)
    expect(response.body).to include("Email or password is incorrect.")

    get root_path
    expect(response).to redirect_to(new_session_path)
  end

  it "requires sign-in again after the session expires" do
    post session_path, params: { login: { email: user.email, password: password } }

    travel 8.hours do
      get root_path
      expect(response).to redirect_to(new_session_path)
    end
  end
end
