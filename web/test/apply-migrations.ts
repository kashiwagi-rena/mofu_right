import { applyD1Migrations } from "cloudflare:test";
import { env } from "cloudflare:workers";

// テスト用の D1 に、本番と同じマイグレーション（drizzle/*.sql）を当てる
await applyD1Migrations(env.DB, env.TEST_MIGRATIONS);
