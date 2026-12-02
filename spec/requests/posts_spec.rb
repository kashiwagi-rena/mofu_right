require "rails_helper"

RSpec.describe "Posts", type: :request do
  let(:user) { create(:user) }

  describe "GET /posts" do
    it "ログインしていなくても一覧を見られる" do
      create(:post, name: "たま")
      get posts_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include "たま"
    end
  end

  describe "GET /posts/:id" do
    let(:post_record) { create(:post) }

    it "詳細を見られる" do
      get post_path(post_record)
      expect(response).to have_http_status(:ok)
    end

    # X（Twitter）のカードに投稿画像を出すための OGP。SPA にしない理由そのもの。
    it "X のシェアリンクは、投稿名に & や # があっても壊れない" do
      tricky = create(:post, name: "た&ま#1")
      get post_path(tricky)

      href = Nokogiri::HTML(response.body).at('a[href^="https://twitter.com/share"]')["href"]
      params = URI.decode_www_form(URI(href).query).to_h

      expect(params["text"]).to include "「た&ま#1」は正義"
      expect(params["hashtags"]).to eq "もふは正義,もふもふ"
      expect(params.keys).to contain_exactly("url", "text", "hashtags")
    end

    it "og:image と twitter:image に投稿画像の URL が入る" do
      get post_path(post_record)
      html = Nokogiri::HTML(response.body)
      image_path = "/uploads/post/post_image/#{post_record.id}/cat.png"

      expect(html.at('meta[property="og:image"]')["content"]).to end_with image_path
      expect(html.at('meta[name="twitter:image"]')["content"]).to end_with image_path
    end
  end

  describe "GET /posts/new" do
    it "ログインしていなければログイン画面へ" do
      get new_post_path
      expect(response).to redirect_to new_user_session_path
    end
  end

  describe "POST /posts" do
    let(:params) { { post: { name: "たま", body: "まんまるおめめ", post_image: cat_image } } }

    context "ログイン中" do
      before { sign_in user }

      it "動物の写真なら投稿できる" do
        stub_rekognition_labels("Cat", "Animal")
        expect { post posts_path, params: params }.to change(Post, :count).by(1)
        expect(response).to redirect_to post_path(Post.last)
      end

      it "人間が写っていると投稿できない" do
        stub_rekognition_labels("Person", "Cat")
        expect { post posts_path, params: params }.not_to change(Post, :count)
        expect(response.body).to include "人間が写っています"
      end

      it "動物でも人間でもない写真は投稿できない" do
        stub_rekognition_labels("Car")
        expect { post posts_path, params: params }.not_to change(Post, :count)
      end

      it "名前がないと投稿できない" do
        params[:post][:name] = ""
        expect { post posts_path, params: params }.not_to change(Post, :count)
      end

      it "動物でも人間でもないときは、そのことを表示する" do
        stub_rekognition_labels("Car")
        post posts_path, params: params
        expect(response.body).to include "ﾓﾌｼﾞｬﾅｲ"
      end

      # Turbo はフォーム送信の結果が 200 だと画面を更新しない。失敗は 422 で返す必要がある。
      it "失敗したときは 422 を返す" do
        params[:post][:name] = ""
        post posts_path, params: params
        expect(response).to have_http_status(:unprocessable_entity)
      end
    end

    it "ログインしていなければログイン画面へ" do
      expect { post posts_path, params: params }.not_to change(Post, :count)
      post posts_path, params: params
      expect(response).to redirect_to new_user_session_path
    end
  end

  describe "編集・更新・削除" do
    let(:own_post) { create(:post, user: user, name: "たま") }
    let(:others_post) { create(:post) }

    before { sign_in user }

    it "自分の投稿は編集画面を開ける" do
      get edit_post_path(own_post)
      expect(response).to have_http_status(:ok)
    end

    it "自分の投稿は更新できる" do
      patch post_path(own_post), params: { post: { name: "みけ" } }
      expect(response).to redirect_to post_path(own_post)
      expect(own_post.reload.name).to eq "みけ"
    end

    it "自分の投稿は削除できる" do
      own_post
      expect { delete post_path(own_post) }.to change(Post, :count).by(-1)
      expect(response).to redirect_to posts_path
    end

    # sign_in のログイン状態は「最初のリクエスト」で Cookie に保存される。
    # 1 つのテストで例外が出るリクエストを続けると、2 回目以降は未ログイン扱いになるので、1 テスト 1 リクエストにする。
    context "他人の投稿" do
      it "編集画面を開けない" do
        expect { get edit_post_path(others_post) }.to raise_error(ActiveRecord::RecordNotFound)
      end

      it "更新できない" do
        expect {
          patch post_path(others_post), params: { post: { name: "のっとり" } }
        }.to raise_error(ActiveRecord::RecordNotFound)
        expect(others_post.reload.name).to eq "たま"
      end

      it "削除できない" do
        others_post
        expect { delete post_path(others_post) }.to raise_error(ActiveRecord::RecordNotFound)
        expect(Post.exists?(others_post.id)).to be true
      end
    end
  end

  describe "GET /posts/greats" do
    it "いいねした投稿の一覧を見られる" do
      pending "posts/greats.html.erb がない"
      sign_in user
      get greats_posts_path
      expect(response).to have_http_status(:ok)
    end
  end
end
