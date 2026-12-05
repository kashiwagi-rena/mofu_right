import { useEffect, useState } from "react";
import { client } from "./api";

// Phase 1 では「React が表示され、Hono の API とつながる」ことだけを確かめる。
// 画面は Phase 5 で作る。
export default function App() {
  const [status, setStatus] = useState<"loading" | "ok" | "error">("loading");

  useEffect(() => {
    client.api.health
      .$get()
      .then((res) => res.json())
      .then((data) => setStatus(data.ok ? "ok" : "error"))
      .catch(() => setStatus("error"));
  }, []);

  return (
    <main className="min-h-screen flex flex-col items-center justify-center gap-4 font-yomogi">
      <img src="/logo_nikukyu.jpg" alt="もふは正義" className="w-32 rounded-full" />
      <h1 className="text-3xl">もふは正義</h1>
      <p className="badge badge-primary">API: {status}</p>
    </main>
  );
}
