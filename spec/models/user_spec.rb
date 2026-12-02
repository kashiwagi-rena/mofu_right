require "rails_helper"

RSpec.describe User, type: :model do
  describe "#own?" do
    it "自分の投稿なら true" do
      user = create(:user)
      expect(user.own?(create(:post, user: user))).to be true
      expect(user.own?(create(:post))).to be false
    end
  end

  describe "#great / #ungreat / #great?" do
    it "いいねして、取り消せる" do
      user = create(:user)
      post = create(:post)

      user.great(post)
      expect(user.great?(post)).to be true

      user.ungreat(post)
      expect(user.reload.great?(post)).to be false
    end
  end

  describe ".from_omniauth" do
    let(:auth) do
      OmniAuth::AuthHash.new(provider: "google_oauth2", uid: "uid-1", info: { email: "neko@example.com" })
    end

    it "初めてのログインならユーザーを作る" do
      expect { User.from_omniauth(auth) }.to change(User, :count).by(1)
      expect(User.last.email).to eq "neko@example.com"
    end

    it "2回目以降は同じユーザーを返す" do
      first = User.from_omniauth(auth)
      expect { User.from_omniauth(auth) }.not_to change(User, :count)
      expect(User.from_omniauth(auth)).to eq first
    end
  end
end
