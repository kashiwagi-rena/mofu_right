require "rails_helper"

RSpec.describe "ログイン・ログアウト", type: :system do
  let!(:user) { create(:user, email: "neko@example.com", password: "password") }

  it "メールアドレスとパスワードでログインできる" do
    visit new_user_session_path
    fill_in "user[email]", with: "neko@example.com"
    fill_in "user[password]", with: "password"
    click_button I18n.t("devise.sessions.new.sign_in")

    expect(page).to have_current_path posts_path
    expect(page).to have_button "ログアウト"
  end

  # Turbo では link_to の method: :post が効かず GET になるため、button_to（本物の POST フォーム）にしている
  it "Google ログインのボタンは POST で送信される" do
    visit new_user_session_path
    expect(page).to have_css "form[action='/users/auth/google_oauth2'][method='post'][data-turbo='false']"
  end

  it "ログアウトできる" do
    sign_in user
    visit posts_path
    click_button "ログアウト"

    expect(page).to have_link "ログイン"
  end
end
