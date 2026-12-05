import { hc } from "hono/client";
import type { AppType } from "../worker";

// Hono RPC のクライアント。サーバーの API の型がそのまま使えるので、
// URL やレスポンスの形を間違えると TypeScript がエラーにしてくれる。
export const client = hc<AppType>("/");
