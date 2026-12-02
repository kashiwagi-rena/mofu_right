require "rails_helper"

RSpec.describe Great, type: :model do
  it "同じユーザーが同じ投稿に2回いいねできない" do
    great = create(:great)
    duplicate = build(:great, user: great.user, post: great.post)

    expect(duplicate).to be_invalid
  end
end
