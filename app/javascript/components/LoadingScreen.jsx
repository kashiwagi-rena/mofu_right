import { useEffect, useState } from "react"
import { flushSync } from "react-dom"

// 一瞬で終わる通信（いいね等）でチラつかないよう、少し待ってから表示する
const SHOW_DELAY_MS = 300

// Turbo のページ遷移・フォーム送信中に表示するローディング画面。
// 投稿時は S3 へのアップロード + Rekognition の判定で時間がかかるので、特に効果がある。
//
// ※ 最初のページ表示（URL を直接開いたとき）には出ない。
//   React は JS が読み込まれてから動くため、その時点でページの読み込みはほぼ終わっている。
export default function LoadingScreen({ pawImage, message = "もふもふ読み込み中…" }) {
  const [visible, setVisible] = useState(false)

  useEffect(() => {
    let timer = null

    const start = () => {
      clearTimeout(timer)
      timer = setTimeout(() => setVisible(true), SHOW_DELAY_MS)
    }
    const stop = () => {
      clearTimeout(timer)
      setVisible(false)
    }
    // Turbo は遷移前の画面をキャッシュ（スナップショット）する。
    // ローディング表示が写り込んだまま「戻る」で復元されないよう、同期的に消しておく。
    const stopBeforeCache = () => {
      clearTimeout(timer)
      flushSync(() => setVisible(false))
    }

    const listeners = [
      ["turbo:visit", start],
      ["turbo:submit-start", start],
      ["turbo:load", stop],
      ["turbo:submit-end", stop],
      ["turbo:fetch-request-error", stop],
      ["turbo:before-cache", stopBeforeCache],
    ]
    listeners.forEach(([event, handler]) => document.addEventListener(event, handler))

    // Turbo の遷移で画面が差し替わると、この関数が呼ばれて後片付けされる
    return () => {
      clearTimeout(timer)
      listeners.forEach(([event, handler]) => document.removeEventListener(event, handler))
    }
  }, [])

  // role="status" の要素は常に置いておき、中身だけ出し入れする
  // （スクリーンリーダーは「最初からある領域の変化」を読み上げるため）
  return (
    <div role="status" aria-live="polite">
      {visible && (
        <div className="loading-screen fixed inset-0 z-50 flex flex-col items-center justify-center bg-white/80 font-yomogi">
          <div className="flex gap-4">
            {[0, 1, 2].map((i) => (
              <img
                key={i}
                src={pawImage}
                alt=""
                className="loading-screen__paw"
                style={{ animationDelay: `${i * 0.15}s` }}
              />
            ))}
          </div>
          <p className="mt-4 text-xl text-pink-500">{message}</p>
        </div>
      )}
    </div>
  )
}
