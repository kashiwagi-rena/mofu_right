require "rails_helper"

RSpec.describe "TOP ページ", type: :system do
  it "説明が表示され、一覧画面へ移動できる" do
    visit root_path
    expect(page).to have_content "「もふは正義」の使い方"

    click_button "🐾もふもふの世界へ🐾"
    expect(page).to have_current_path posts_path
  end
end
