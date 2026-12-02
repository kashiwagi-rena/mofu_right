# JavaScript を動かさない rack_test ドライバ（高速・CI にブラウザ不要）。
# Turbo や React の動きを確かめたくなったら、そのテストだけ selenium 等に切り替える。
RSpec.configure do |config|
  config.before(:each, type: :system) do
    driven_by :rack_test
  end
end
