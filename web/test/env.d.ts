import type { D1Migration } from "@cloudflare/vitest-plugin";

// テストだけで使う binding（vitest.config.ts で渡している）
declare global {
  namespace Cloudflare {
    interface Env {
      TEST_MIGRATIONS: D1Migration[];
    }
  }
}
