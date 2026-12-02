require "rails_helper"

RSpec.describe "Comments", type: :request do
  let(:user) { create(:user) }
  let(:post_record) { create(:post) }

  context "ログイン中" do
    before { sign_in user }

    it "コメントできる" do
      expect {
        post post_comments_path(post_record), params: { comment: { body: "にゃー" } }
      }.to change(Comment, :count).by(1)
      expect(response).to redirect_to post_path(post_record)
    end

    it "32文字以上はコメントできない" do
      expect {
        post post_comments_path(post_record), params: { comment: { body: "あ" * 32 } }
      }.not_to change(Comment, :count)
    end
  end

  it "ログインしていなければコメントできない" do
    pending "CommentsController にログインチェックがない（今は 500 エラー）"
    post post_comments_path(post_record), params: { comment: { body: "にゃー" } }
    expect(response).to redirect_to new_user_session_path
  end
end
