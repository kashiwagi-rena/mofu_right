# アップグレード計画（2026-12 作成）

「もふは正義」の言語・フレームワーク・ライブラリを、サポートが続いているバージョンに上げるための計画。
**機能は変えない**ことを前提にする。

---

## 1. 現状と目標

### サポート切れ（最優先）

| 対象 | 現在 | 状態 | 目標 |
|---|---|---|---|
| Ruby | 3.1.2 | **2025-03 にサポート終了**（セキュリティ修正なし） | 4.0 系（サポート 2029-03 まで） |
| Rails | 7.0.4.3 | **2025 年にサポート終了**（最終版は 7.0.10） | 8.1 系（セキュリティ修正 2027-10 まで） |
| Node.js | 16.16.0 | **2023 年にサポート終了** | 26 LTS（サポート 2029-04 まで） |

### 古いライブラリ（主なもの）

| 対象 | 現在 | 最新 | 備考 |
|---|---|---|---|
| Tailwind CSS | 3.3.2 | 4.3 | 設定が JS → CSS に移る大きな変更 |
| daisyUI | 2.52 | 5.8 | 2 → 5 で 3 世代分のクラス名変更がある |
| Turbo（turbo-rails） | 7.3 / gem 1.4 | 8.0 / gem 2 系 | ページ遷移・フォーム送信の挙動を要確認 |
| esbuild | 0.18 | 0.28 | |
| Devise | 4.9.2 | 5.0 | |
| CarrierWave | **3.0.0.beta** | 3.1 系 | 本番でベータ版を使っている |
| Puma | 5.6 | 最新 | |
| Bundler | 2.4.7 | 最新 | |

---

## 2. 現状のリスク

1. **テストが 1 本もない**（`test/` も `spec/` もない）
   - 上げた結果、壊れたかどうかを手で触って確かめるしかない
   - → **アップグレードの前に、最低限のテストを書く（フェーズ 0）**
2. CI（GitHub Actions）がない
3. CSS のビルドが 2 系統ある
   - `tailwindcss-rails` gem（`config/tailwind.config.js` → `tailwind.css`）
   - `cssbundling-rails` + yarn（`tailwind.config.js` → `application.css`）
   - レイアウトで両方読み込んでいる。どちらが効いているのか分かりにくい
4. lock ファイルが 2 つある（`yarn.lock` / `package-lock.json`）
5. ビルド成果物（`app/assets/builds/*`）が `.gitignore` にあるのに、git の管理下に残っている

---

## 3. 進め方の原則

- **1 回に 1 つだけ上げる。** Ruby と Rails を同時に上げると、壊れたときに原因が分からない
- **Rails はマイナーバージョンを 1 つずつ上げる**（7.0 → 7.1 → 7.2 → 8.0 → 8.1）
  - 公式の「Upgrading Ruby on Rails」ガイドも、1 段ずつ上げることを推奨している
  - 各段で `bin/rails app:update` を実行し、`config.load_defaults` も 1 段ずつ上げる
- **1 フェーズ = 1 ブランチ = 1 PR。** 各 PR で「テストが通る」「本番相当で手動確認」を完了条件にする
- 非推奨警告（deprecation warning）を 0 にしてから次の段へ進む

---

## 4. フェーズ別の計画

### フェーズ 0：安全網を作る（アップグレード前）

ブランチ例：`chore/add-tests`、`chore/add-ci`

- [ ] RSpec + Capybara（system spec）を導入
- [ ] 主要な流れのテストを書く（**ここが壊れたら困る**ところ）
  - ログイン／ログアウト（Devise・Google ログインはモック）
  - 投稿の作成（Rekognition と S3 はスタブ：人間あり → 失敗／動物 → 成功／その他 → 失敗）
  - 投稿の一覧・詳細・編集・削除（他人の投稿は編集できないこと）
  - いいね／いいね解除
  - コメント投稿（肉球文字に変換されること）
  - 投稿詳細の OGP の meta タグ（og:image に投稿画像が入ること）
- [ ] GitHub Actions で「テスト・Brakeman・bundler-audit」を PR ごとに実行
- [ ] 既知の不具合・セキュリティ問題を先に直す（上げる前に直すほうが、原因の切り分けが楽）
  - `PostsController` の `before_action` に `:create` / `:greats` が抜けている
  - `GreatsController` / `CommentsController` にログインチェックがない
  - Rekognition の判定前に、画像が公開 S3 に置かれている
  - Twitter シェア URL のエスケープ漏れ
  - `posts/greats.html.erb` がない、`edit.html.erb` の `</dev>`
  - 失敗時の `render :new` に `status: :unprocessable_entity` がない（Turbo では画面が更新されない）

### フェーズ 1：周辺の整理

ブランチ例：`chore/cleanup-build`

- [ ] CSS ビルドを 1 系統にまとめる（`tailwindcss-rails` gem に寄せるのがおすすめ）
- [ ] `package-lock.json` を削除し、yarn に一本化
- [ ] `git rm --cached app/assets/builds/*`
- [ ] Bundler を最新へ

### フェーズ 2：Ruby 3.1 → 3.3（Rails 7.0 のまま）

ブランチ例：`chore/upgrade-ruby-3.3`

- Rails 7.0 で無理なく動く範囲で、先に Ruby を上げる
- `.ruby-version` / `Gemfile` / `Dockerfile` の `RUBY_VERSION` を揃える
- `pry-byebug` は `debug` gem と役割がかぶるので、削除を検討

### フェーズ 3：Rails 7.0 → 7.1 → 7.2

ブランチ例：`chore/upgrade-rails-7.1`、`chore/upgrade-rails-7.2`

- `bin/rails app:update` で設定ファイルの差分を 1 つずつ確認
- `config.load_defaults` を 7.1 → 7.2 と上げる
- 7.2 の新機能 `allow_browser`（古いブラウザを弾く）は**入れるかどうか要検討**
  - X（Twitter）の OGP クローラが弾かれないか確認すること
- Devise 5 / CarrierWave 3.1 / omniauth 系もこのタイミングで上げる

### フェーズ 4：Rails 7.2 → 8.0 → 8.1

ブランチ例：`chore/upgrade-rails-8.0`、`chore/upgrade-rails-8.1`

- Rails 8 の新しい標準（Propshaft、Solid Queue、Kamal など）は**今回は入れない**
  - 「機能を変えない」方針のため。Sprockets・Fly.io のままで動く
- 8.1 では `schema.rb` のカラム順が変わる点に注意（差分が大きく出るが、中身は同じ）

### フェーズ 5：Ruby 3.3 → 4.0

ブランチ例：`chore/upgrade-ruby-4.0`

- Rails 8.1 になってから上げる
- 自作 gem `pad_character` が Ruby 4.0 で動くか、先に確認する（必要ならそちらも更新）

### フェーズ 6：フロントエンド

ブランチ例：`chore/upgrade-node`、`chore/upgrade-turbo-8`、`chore/upgrade-tailwind-4`

- [ ] Node 16 → 26 LTS（`.node-version`、`Dockerfile` の `NODE_VERSION`）
- [ ] esbuild 0.18 → 0.28
- [ ] Turbo 7 → 8（`turbo-rails` gem 2 系 + npm 8 系）
  - いいねボタン（turbo-frame）・削除確認ダイアログ（`turbo_confirm`）・ログアウトを重点的に確認
- [ ] Tailwind 3 → 4 + daisyUI 2 → 5（**一番見た目が崩れやすい**）
  - 公式の移行ツール `npx @tailwindcss/upgrade` を使う
  - daisyUI 5 は Tailwind 4 が必須なので、同じ PR で上げる
  - テーマ `cupcake` の色が変わっていないか、全画面のスクリーンショットを比較する
  - `@tailwindcss/line-clamp` は Tailwind 本体に取り込まれたので削除

### フェーズ 7：インフラ

- [ ] `dockerfile-rails` で Dockerfile を再生成（Ruby / Node のバージョンを反映）
- [ ] Fly.io のステージング環境で動作確認してから本番へ
- [ ] PostgreSQL のバージョンも確認（Fly.io 側）

---

## 5. 各フェーズの完了条件

- [ ] CI（テスト・Brakeman・bundler-audit）が通る
- [ ] 非推奨警告が出ていない（`log/test.log` を確認）
- [ ] ローカルで手動確認：ログイン → 投稿 → いいね → コメント → 削除
- [ ] 投稿詳細ページの URL を X に貼り、OGP カードに画像が出る

---

## 6. React 導入ブランチとの関係

- `feature/introduce_react` は Tailwind の設定ファイル（content に `.jsx` を追加）に手を入れている
- Tailwind 4 では設定が CSS の `@source` に移るので、**React の PR を先にマージしてから**フェーズ 6 に入る
