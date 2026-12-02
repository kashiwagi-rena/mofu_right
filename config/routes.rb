Rails.application.routes.draw do
  # ヘルスチェック用。kamal-proxy がここに定期的にアクセスし、200 が返ればアプリが動いていると判断する。
  # （Rails 7.1 以降の rails/health#show と同じ役割。DB には触らない）
  get "up" => proc { [200, { "Content-Type" => "text/plain" }, ["OK"]] }, as: :rails_health_check

  devise_for :users, controllers: {
    omniauth_callbacks: "users/omniauth_callbacks"
  }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
  root "top#first_view"

  resources :posts do
    resources :comments, only: %i[create], shallow: true
    collection do
      get :greats
    end
  end
  resources :greats, only: %i[create destroy]

  get '/privacy_policy', to: 'top#privacy_policy'  
end
