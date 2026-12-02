require "rails_helper"

# 一時的: CSS 比較のためにページの HTML をログに出す（このブランチはマージしない）
RSpec.describe "HTML snapshots", type: :request do
  def dump(name)
    puts "=====SNAPSHOT-BEGIN #{name}====="
    puts response.body
    puts "=====SNAPSHOT-END #{name}====="
  end

  it "dumps" do
    me = create(:user)
    mine = create(:post, user: me, name: "じぶんのたま", body: "まんまるおめめ")
    other = create(:post, name: "よそのみけ", body: "しっぽふわふわ")
    create(:comment, post: other, body: "にゃー")
    create(:great, post: other, user: me)

    get root_path; dump("top")
    get new_user_session_path; dump("sign_in")
    get new_user_registration_path; dump("sign_up")
    get posts_path; dump("index_guest")

    sign_in me
    get posts_path; dump("index_user")
    get post_path(other); dump("show_other")
    get post_path(mine); dump("show_mine")
    get new_post_path; dump("new")
    get edit_post_path(mine); dump("edit")
    post posts_path, params: { post: { name: "", body: "", post_image: cat_image } }; dump("new_error")
  end
end
