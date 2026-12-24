Rails.application.routes.draw do
  resources :users, only: [:index] do
    post :sign_in, on: :member
    post :sign_out, on: :collection
    post :impersonate, on: :member
    post :stop_impersonating, on: :collection
  end

  resources :accounts, only: [:index] do
    post :sign_in, on: :member
    post :sign_out, on: :collection
    post :impersonate, on: :member
    post :stop_impersonating, on: :collection
  end
end
