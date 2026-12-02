module PostsHelper
  # X（Twitter）のシェア用 URL を作る。
  #
  # 文字列を "...?text=#{post.name}" のようにつなげると、投稿名に & や # が入ったとき
  # URL のパラメータが壊れたり、別のパラメータを差し込まれたりする。
  # to_query は値を URL エンコードしてくれるので、どんな投稿名でも安全。
  def twitter_share_url(post, url: request.url)
    query = {
      url: url,
      text: "みてみて🐾\n\n「#{post.name}」は正義🐾\n\n",
      hashtags: "もふは正義,もふもふ"
    }.to_query

    "https://twitter.com/share?#{query}"
  end
end
