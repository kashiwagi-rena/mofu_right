require "rails_helper"

RSpec.describe Post, type: :model do
  describe "バリデーション" do
    it "名前・本文・画像があれば有効" do
      expect(build(:post)).to be_valid
    end

    it "名前がないと無効" do
      expect(build(:post, name: "")).to be_invalid
    end

    it "本文がないと無効" do
      expect(build(:post, body: "")).to be_invalid
    end

    it "名前は31文字まで" do
      expect(build(:post, name: "あ" * 31)).to be_valid
      expect(build(:post, name: "あ" * 32)).to be_invalid
    end

    it "本文は31文字まで" do
      expect(build(:post, body: "あ" * 31)).to be_valid
      expect(build(:post, body: "あ" * 32)).to be_invalid
    end
  end

  describe "#greats_by?" do
    it "いいねしたユーザーなら true、していなければ false" do
      post = create(:post)
      fan = create(:user)
      stranger = create(:user)
      create(:great, post: post, user: fan)

      expect(post.greats_by?(fan)).to be true
      expect(post.greats_by?(stranger)).to be false
    end
  end

  it "削除するとコメントといいねも消える" do
    post = create(:post)
    create(:comment, post: post)
    create(:great, post: post)

    expect { post.destroy }.to change(Comment, :count).by(-1).and change(Great, :count).by(-1)
  end
end
