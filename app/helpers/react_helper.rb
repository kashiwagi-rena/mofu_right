module ReactHelper
  # ERB に React コンポーネントを埋め込む。
  #
  #   <%= react_component "Footer", { privacyPolicyPath: privacy_policy_path } %>
  #
  # props は JSON にして data 属性に入れる。tag.div が属性値をエスケープするので、
  # ユーザーが入力した文字列（投稿名など）を props に入れても HTML は壊れない。
  # ※ ここで raw / html_safe を使ってはいけない（XSS の原因になる）
  def react_component(name, props = {}, **html_options)
    data = (html_options.delete(:data) || {}).merge(
      controller: "react",
      react_component_value: name,
      react_props_value: props.to_json
    )

    tag.div(**html_options, data: data)
  end
end
