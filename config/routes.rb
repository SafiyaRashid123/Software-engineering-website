Rails.application.routes.draw do
  root 'classrooms#index'
  get '/login', to: 'sessions#new'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'
  resources :classrooms, only: [:index, :show] do
    resources :rounds, only: [:new, :create, :show] do
      post :assign, on: :member
      post :release, on: :member
      post :reopen, on: :member
      post :submit, on: :member
    end
  end
  resources :assignments, only: [:show, :update]
end
