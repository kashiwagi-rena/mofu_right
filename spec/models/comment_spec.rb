require "rails_helper"

RSpec.describe Comment, type: :model do
  it "本文があれば有効" do
    expect(build(:comment)).to be_valid
  end

  it "本文がないと無効" do
    expect(build(:comment, body: "")).to be_invalid
  end

  it "本文は31文字まで" do
    expect(build(:comment, body: "あ" * 31)).to be_valid
    expect(build(:comment, body: "あ" * 32)).to be_invalid
  end
end
