# Google ログインの開始は POST だけ許可する（OmniAuth 2 の既定値）。
# GET を許可すると、外部サイトから勝手にログインを開始させる攻撃（ログイン CSRF / CVE-2015-9284）ができてしまう。
# ログインボタンは app/views/devise/shared/_links.html.erb で button_to（POST）にしている。
OmniAuth.config.allowed_request_methods = [:post]
