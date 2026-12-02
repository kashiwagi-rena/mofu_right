// Tailwind の設定はこのファイルだけ。`yarn build:css` で app/assets/builds/application.css を作る。
//
// 以前は tailwindcss-rails gem（config/tailwind.config.js → tailwind.css）と
// cssbundling-rails（このファイル → application.css）の 2 系統があり、レイアウトで両方を読み込んでいた。
module.exports = {
  content: [
    './public/*.html',
    './app/helpers/**/*.rb',
    './app/javascript/**/*.js',
    './app/views/**/*.{erb,haml,html,slim}',
  ],
  theme: {
    extend: {
      fontFamily: {
        yomogi: ['Yomogi', 'cursive'],
      },
    },
  },
  plugins: [
    require('@tailwindcss/forms'),
    require('daisyui'),
  ],
  daisyui: {
    themes: ['cupcake'],
  },
}
