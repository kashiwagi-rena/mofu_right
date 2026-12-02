require "rails_helper"

RSpec.describe "ヘルスチェック", type: :request do
  it "GET /up は 200 と OK を返す（kamal-proxy がアプリの起動を確認するのに使う）" do
    get "/up"
    expect(response).to have_http_status(:ok)
    expect(response.body).to eq "OK"
  end
end
