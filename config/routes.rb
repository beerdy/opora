Rails.application.routes.draw do
  get 'test_slider/index'
  mount ActionText::Engine => "/actiontext"
  ActiveAdmin.routes(self)
    devise_for :users
  devise_for :admin_users, ActiveAdmin::Devise.config

  root 'pages#training'

  get 'training', to: 'pages#training'
  resources :products, only: [:index, :show], path: 'equipment'
  resources :reviews, only: [:index]
  get '/sitemap.xml', to: 'sitemaps#index', defaults: { format: 'xml' }
end
