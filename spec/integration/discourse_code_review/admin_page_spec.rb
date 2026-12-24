# frozen_string_literal: true

describe "Code review admin page" do
  before do
    SiteSetting.code_review_enabled = true
    SiteSetting.code_review_github_webhook_secret = "github webhook secret"
    SiteSetting.code_review_github_organizations = "org"
  end

  context "when user is not signed in" do
    it "is inaccessible" do
      get "/admin/plugins/code-review"

      expect(response.status).to eq(404)
    end
  end

  context "when user is not staff" do
    before { sign_in Fabricate(:user) }

    it "is inaccessible" do
      get "/admin/plugins/code-review"

      expect(response.status).to eq(404)
    end
  end

  context "when user is admin" do
    fab!(:admin)

    before { sign_in(admin) }

    it "is accessible" do
      get "/admin/plugins/code-review"

      expect(response.status).to eq(200)
    end
  end
end
