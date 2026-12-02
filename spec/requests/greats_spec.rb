require "rails_helper"

RSpec.describe "Greats", type: :request do
  let(:user) { create(:user) }
  let(:post_record) { create(:post) }

  context "ログイン中" do
    before { sign_in user }

    it "いいねできる" do
      expect { post greats_path(post_id: post_record.id) }.to change(Great, :count).by(1)
    end

    it "いいねを取り消せる" do
      great = create(:great, user: user, post: post_record)
      expect { delete great_path(great) }.to change(Great, :count).by(-1)
    end

    it "他人のいいねは取り消せない" do
      others_great = create(:great, post: post_record)
      expect { delete great_path(others_great) }.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  it "ログインしていなければいいねできない" do
    pending "GreatsController にログインチェックがない（今は 500 エラー）"
    post greats_path(post_id: post_record.id)
    expect(response).to redirect_to new_user_session_path
  end
end
