import { Controller } from "@hotwired/stimulus"
import { createElement } from "react"
import { createRoot } from "react-dom/client"
import components from "../components"

// ERB の中に React コンポーネントを「島（アイランド）」として埋め込むためのコントローラ。
//
// 使い方（ERB）:
//   <%= react_component "Footer", { privacyPolicyPath: privacy_policy_path } %>
//
// Turbo でページ遷移すると要素が差し替わるため、
// Stimulus の connect / disconnect に合わせて React のマウント / アンマウントを行う。
export default class extends Controller {
  static values = {
    component: String,
    props: { type: Object, default: {} },
  }

  connect() {
    const Component = components[this.componentValue]
    if (!Component) {
      console.error(`[react] 未登録のコンポーネントです: ${this.componentValue}`)
      return
    }

    this.root = createRoot(this.element)
    this.root.render(createElement(Component, this.propsValue))
  }

  disconnect() {
    this.root?.unmount()
    this.root = null
  }
}
