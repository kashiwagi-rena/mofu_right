import { sql } from "drizzle-orm";
import {
  index,
  integer,
  sqliteTable,
  text,
  uniqueIndex,
} from "drizzle-orm/sqlite-core";

// Rails の db/schema.rb を D1（SQLite）向けに作り直したもの。
// - Google 認証だけにしたので、Devise のパスワード関連のカラムは無い
// - 日時は UNIX 時間（秒）の整数で持つ。Drizzle が Date に変換してくれる

const timestamps = {
  createdAt: integer("created_at", { mode: "timestamp" })
    .notNull()
    .default(sql`(unixepoch())`),
  updatedAt: integer("updated_at", { mode: "timestamp" })
    .notNull()
    .default(sql`(unixepoch())`)
    .$onUpdate(() => new Date()),
};

export const users = sqliteTable(
  "users",
  {
    id: integer("id").primaryKey({ autoIncrement: true }),
    email: text("email").notNull(),
    // 今は "google" だけ。将来ほかのログイン方法を増やしても、テーブルを変えずに済む
    provider: text("provider").notNull(),
    // Google の「sub」（ユーザーごとに変わらない ID）。メールアドレスは変わりうるので、こちらで本人を特定する
    uid: text("uid").notNull(),
    ...timestamps,
  },
  (t) => [
    uniqueIndex("users_provider_uid_unique").on(t.provider, t.uid),
    uniqueIndex("users_email_unique").on(t.email),
  ],
);

// ログイン状態（セッション）。Devise は Cookie にユーザー情報を暗号化して入れていたが、
// ここではランダムなトークンを Cookie に入れ、DB には「トークンのハッシュ」だけを保存する。
// → DB の中身が漏れても、そこからログイン用の Cookie は作れない
export const sessions = sqliteTable(
  "sessions",
  {
    // トークンの SHA-256（16進数）
    id: text("id").primaryKey(),
    userId: integer("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    expiresAt: integer("expires_at", { mode: "timestamp" }).notNull(),
    createdAt: timestamps.createdAt,
  },
  (t) => [index("sessions_user_id_idx").on(t.userId)],
);

export const posts = sqliteTable(
  "posts",
  {
    id: integer("id").primaryKey({ autoIncrement: true }),
    userId: integer("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    // タイトル・本文とも 31 文字まで（短歌と同じ）。文字数のチェックは API 側（zod）で行う
    name: text("name").notNull(),
    body: text("body").notNull(),
    // R2 に保存した画像のキー（例: posts/xxxxxxxx.jpg）
    imageKey: text("image_key").notNull(),
    ...timestamps,
  },
  (t) => [
    index("posts_user_id_idx").on(t.userId),
    // 一覧は新しい順に並べるので、created_at にもインデックスを張る
    index("posts_created_at_idx").on(t.createdAt),
  ],
);

export const comments = sqliteTable(
  "comments",
  {
    id: integer("id").primaryKey({ autoIncrement: true }),
    userId: integer("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    postId: integer("post_id")
      .notNull()
      .references(() => posts.id, { onDelete: "cascade" }),
    body: text("body").notNull(),
    ...timestamps,
  },
  (t) => [
    index("comments_post_id_idx").on(t.postId),
    index("comments_user_id_idx").on(t.userId),
  ],
);

// いいね。1 人が同じ投稿に付けられるのは 1 回だけ（DB のユニーク制約で保証する）
export const greats = sqliteTable(
  "greats",
  {
    id: integer("id").primaryKey({ autoIncrement: true }),
    userId: integer("user_id")
      .notNull()
      .references(() => users.id, { onDelete: "cascade" }),
    postId: integer("post_id")
      .notNull()
      .references(() => posts.id, { onDelete: "cascade" }),
    ...timestamps,
  },
  (t) => [
    uniqueIndex("greats_user_id_post_id_unique").on(t.userId, t.postId),
    index("greats_post_id_idx").on(t.postId),
  ],
);
