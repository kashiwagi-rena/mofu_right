# Google ログインを本物の Google に繋がずにテストする
OmniAuth.config.test_mode = true

module OmniauthHelper
  def mock_google_auth(uid: "google-uid-1", email: "neko@example.com")
    OmniAuth.config.mock_auth[:google_oauth2] = OmniAuth::AuthHash.new(
      provider: "google_oauth2",
      uid: uid,
      info: { email: email }
    )
  end
end

RSpec.configure do |config|
  config.include OmniauthHelper
  config.after { OmniAuth.config.mock_auth[:google_oauth2] = nil }
end
