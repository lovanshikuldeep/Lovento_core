Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      scope :auth, controller: :auth do
        post :register
        post :login
        delete :logout
        get :me
        patch :me, action: :update_me
      end

      resources :products, only: %i[index show], param: :slug
      resources :orders, only: %i[index show create], param: :number do
        post :cancel, on: :member
      end

      namespace :admin do
        resource :stats, only: :show
        resources :products, only: %i[index show create update]
        resources :orders, only: %i[index show update], param: :number
        resources :users, only: %i[index update]
      end
    end
  end
end
