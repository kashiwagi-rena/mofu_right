# もふは正義（Hono + React + Cloudflare 版）

Rails 版からの移行先です。移行が完了したら Rails 版は削除します。

## 構成

| 役割 | 使うもの |
|---|---|
| API | [Hono](https://hono.dev/)（`src/worker/`） |
| 画面 | React 19 + Tailwind CSS 4 + daisyUI 5（`src/react-app/`） |
| 実行環境 | Cloudflare Workers（API と画面を 1 つの Worker で配信） |
| DB | Cloudflare D1（SQLite）＋ [Drizzle ORM](https://orm.drizzle.team/) |
| 画像 | Cloudflare R2（Phase 4 で追加） |
| 認証 | Google ログインのみ（Phase 2 で追加） |
| 動物判定 | AWS Rekognition（Phase 4 で追加） |

## はじめかた

```sh
cd web
npm install
cp .dev.vars.example .dev.vars   # 値を入れる。.dev.vars は絶対にコミットしない
npm run db:migrate:local         # ローカルの D1 にテーブルを作る
npm run dev                      # http://localhost:5173
```

## よく使うコマンド

| コマンド | 内容 |
|---|---|
| `npm test` | テスト（Workers ランタイム＋ローカル D1 で動く） |
| `npm run typecheck` | 型チェック |
| `npm run db:generate` | `schema.ts` を変えたあとにマイグレーション SQL を作る |
| `npm run cf-typegen` | `wrangler.jsonc` を変えたあとに `Env` の型を作り直す |

## 秘密の値の扱い

- 秘密の値（Google の client secret、AWS のキーなど）は **`wrangler.jsonc` に書かない**。
- 本番は `npx wrangler secret put 名前` で登録する。ローカルは `.dev.vars` に書く。
- 必要な名前は `wrangler.jsonc` の `secrets.required` に並べている。
