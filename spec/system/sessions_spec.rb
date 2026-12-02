require "rails_helper"

RSpec.describe "ログイン・ログアウト", type: :system do
  let!(:user) { create(:user, email: "neko@example.com", password: "password") }

  it "メールアドレスとパスワードでログインできる" do
    visit new_user_session_path
    fill_in "user[email]", with: "neko@example.com"
    fill_in "user[password]", with: "password"
    click_button "ログイン"

    expect(page).to have_current_path posts_path
    expect(page).to have_button "ログアウト"
  end

  it "ログアウトできる" do
    sign_in user
    visit posts_path
    click_button "ログアウト"

    expect(page).to have_link "ログイン"
  end
end
