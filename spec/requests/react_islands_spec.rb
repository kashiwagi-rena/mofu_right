require "rails_helper"

# React の描画には JavaScript が必要なのでここでは確かめられない。
# ERB 側が「どのコンポーネントを、どの props で」埋め込んでいるかを確かめる。
RSpec.describe "React のアイランド", type: :request do
  def island(html, name)
    node = Nokogiri::HTML(html).at(%(div[data-controller="react"][data-react-component-value="#{name}"]))
    node && JSON.parse(node["data-react-props-value"])
  end

  it "どのページにもローディング画面が埋め込まれ、肉球画像の URL が渡される" do
    get posts_path
    props = island(response.body, "LoadingScreen")

    expect(props).to be_present
    expect(props["pawImage"]).to match %r{/assets/nikukyu-\h+\.jpg}
  end

  it "TOP ページの両端に肉球が歩くアニメーションが埋め込まれる" do
    get root_path
    sides = Nokogiri::HTML(response.body)
      .css(%(div[data-react-component-value="PawTrail"]))
      .map { |node| JSON.parse(node["data-react-props-value"])["side"] }

    expect(sides).to contain_exactly("left", "right")
  end
end
