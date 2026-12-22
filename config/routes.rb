Rails.application.routes.draw do
  get 'home/index'
  devise_for :users , controllers: {
    registrations: 'registrations'
  }
  namespace :admin do
    get "dashboard", to: "dashboard#index"
    patch "organisers/:id", to: "dashboard#update", as: :organiser_approval
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  resources :categories

  resources :events do
    resources :ticket_types, except: [:index, :show]
    resources :bookings, only: [:new, :create]
    resources :discount_codes, except: [:index, :show]
  end
  resources :bookings, only: [:index, :show, :destroy]

  root "home#index"
  patch "events/:id/publish", to: "events#publish", as: :publish_event
  
  mount LetterOpenerWeb::Engine, at: "/letter_opener"
end
