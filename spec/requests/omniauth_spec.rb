require "rails_helper"

RSpec.describe "Google ログイン", type: :request do
  before { mock_google_auth(uid: "uid-1", email: "neko@example.com") }

  it "初回はユーザーが作られ、一覧画面へ移動する" do
    expect {
      post user_google_oauth2_omniauth_authorize_path
      follow_redirect!
    }.to change(User, :count).by(1)
    expect(response).to redirect_to posts_path
  end

  it "2回目はユーザーが増えない" do
    create(:user, provider: "google_oauth2", uid: "uid-1", email: "neko@example.com")
    expect {
      post user_google_oauth2_omniauth_authorize_path
      follow_redirect!
    }.not_to change(User, :count)
  end

  # セキュリティ: GET でログインを開始できると、他人に勝手にログインさせる攻撃
  # （ログイン CSRF, CVE-2015-9284）ができてしまう。omniauth-rails_csrf_protection は POST しか守らない。
  it "GET ではログインを開始できない" do
    pending "config/initializers/omniauth.rb で GET を許可している"
    get user_google_oauth2_omniauth_authorize_path
    expect(response).to have_http_status(:not_found)
  end
end
