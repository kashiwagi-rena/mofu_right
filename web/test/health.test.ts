import { env, exports } from "cloudflare:workers";
import { describe, expect, it } from "vitest";

describe("ヘルスチェック", () => {
  it("GET /up は 200 で OK を返す", async () => {
    const res = await exports.default.fetch("http://example.com/up");
    expect(res.status).toBe(200);
    expect(await res.text()).toBe("OK");
  });

  it("GET /api/health は JSON を返す", async () => {
    const res = await exports.default.fetch("http://example.com/api/health");
    expect(await res.json()).toEqual({ ok: true });
  });

  it("存在しない API は 404 の JSON を返す", async () => {
    const res = await exports.default.fetch("http://example.com/api/nope");
    expect(res.status).toBe(404);
    expect(await res.json()).toEqual({ error: "Not Found" });
  });

  it("セキュリティヘッダーが付いている", async () => {
    const res = await exports.default.fetch("http://example.com/up");
    expect(res.headers.get("x-content-type-options")).toBe("nosniff");
    expect(res.headers.get("x-frame-options")).toBe("SAMEORIGIN");
  });
});

describe("D1", () => {
  it("マイグレーションでテーブルが作られている", async () => {
    const { results } = await env.DB.prepare(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%' AND name NOT LIKE 'd1_%' AND name NOT LIKE '_cf_%' ORDER BY name",
    ).all<{ name: string }>();
    expect(results.map((r) => r.name)).toEqual([
      "comments",
      "greats",
      "posts",
      "sessions",
      "users",
    ]);
  });
});
