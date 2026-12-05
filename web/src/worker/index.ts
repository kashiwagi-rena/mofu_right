import { Hono } from "hono";
import { secureHeaders } from "hono/secure-headers";

export type AppEnv = { Bindings: Env };

const app = new Hono<AppEnv>();

// セキュリティ関連の HTTP ヘッダーをまとめて付ける（Rails の content_security_policy.rb の代わり）。
// CSP は SPA の HTML 側にも必要になるので、画面を作る Phase 5 で詰める。
app.use("*", secureHeaders());

// ヘルスチェック。DB には触らない（Rails の /up と同じ役割）
app.get("/up", (c) => c.text("OK"));

const api = new Hono<AppEnv>().get("/health", (c) => c.json({ ok: true }));

const routes = app.route("/api", api);

// 存在しない API は JSON で 404 を返す（index.html を返さない）
app.notFound((c) => c.json({ error: "Not Found" }, 404));

// 想定外のエラー。詳細（スタックトレースなど）を利用者に見せない
app.onError((err, c) => {
  console.error(err);
  return c.json({ error: "Internal Server Error" }, 500);
});

// React 側で Hono RPC の型として使う
export type AppType = typeof routes;

export default app;
