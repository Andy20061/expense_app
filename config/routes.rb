Rails.application.routes.draw do
  root "claims#index"

  get    "/login",  to: "sessions#new",     as: :login
  post   "/login",  to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  resources :claims, only: [:index, :show, :new, :create] do
    member do
      post :approve
      post :reject
      post :revise
    end
  end
end
