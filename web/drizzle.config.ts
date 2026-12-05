import { defineConfig } from "drizzle-kit";

// スキーマ（src/worker/db/schema.ts）から D1 用の SQL マイグレーションを drizzle/ に作る。
// 適用は wrangler で行う（npm run db:migrate:local / db:migrate:remote）。
export default defineConfig({
  dialect: "sqlite",
  schema: "./src/worker/db/schema.ts",
  out: "./drizzle",
});
