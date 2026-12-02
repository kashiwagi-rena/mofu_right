// 肉球が下から上へ「歩いていく」アニメーション。
//
// 1 歩ごとに位置（下から何%）と、表示が始まるタイミング（animation-delay）をずらして並べる。
// 全ステップが同じ keyframes（paw-step）で「ふわっと出て → しばらく残って → 消える」を
// 繰り返すので、下から順に足跡がついていくように見える。
// keyframes は app/assets/stylesheets/application.tailwind.css にある。
//
// pawImage は Rails の image_path で作った URL を受け取る。
// 本番では画像の URL が nikukyu-<ハッシュ>.jpg のように変わるため、JS 側に直接書けない。
export default function PawTrail({ pawImage, side = "left", steps = 8, duration = 6 }) {
  return (
    <div className={`paw-trail paw-trail--${side}`} aria-hidden="true">
      {Array.from({ length: steps }, (_, i) => {
        const isOuterFoot = i % 2 === 0

        const style = {
          bottom: `${(i / steps) * 100}%`,
          [side]: isOuterFoot ? "0px" : "32px",
          animationDuration: `${duration}s`,
          animationDelay: `${(i * duration) / steps}s`,
          // 左右の足で少しだけ向きを変える
          "--paw-rotate": isOuterFoot ? "-12deg" : "12deg",
        }

        return <img key={i} src={pawImage} alt="" className="paw-trail__step" style={style} />
      })}
    </div>
  )
}
