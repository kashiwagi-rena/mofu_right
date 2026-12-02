require "rails_helper"

RSpec.describe "投稿・いいね・コメント", type: :system do
  let(:user) { create(:user) }

  before { sign_in user }

  it "もふもふを投稿できる" do
    visit new_post_path
    fill_in "post[name]", with: "たま"
    fill_in "post[body]", with: "まんまるおめめ"
    attach_file "post[post_image]", Rails.root.join("spec/fixtures/files/cat.png")
    find("input[type=submit]").click

    expect(page).to have_content "もふもふの投稿が成功しました！"
    expect(page).to have_content "たま"
  end

  it "他人の投稿にいいねできる" do
    others_post = create(:post)
    visit posts_path

    click_button "js-great-button-for-post-#{others_post.id}"

    expect(others_post.greats.count).to eq 1
    expect(page).to have_css "#great-button-#{others_post.id}", text: "1"
  end

  it "コメントは肉球文字で表示される" do
    others_post = create(:post)
    visit post_path(others_post)

    fill_in "comment[body]", with: "にゃー"
    click_button "投稿"

    expect(page).to have_content "コメント🐾作成"
    expect(page).to have_content "にゃー".to_pad
  end
end
