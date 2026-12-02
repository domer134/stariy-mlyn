# Файл згенеровано `rails new`; маршрути нижче написано власноруч
Rails.application.routes.draw do
  root "home#index"

  # Каталог будинків, пошук вільних дат, iCal для Booking.com (FR-3)
  resources :houses, only: [:index, :show] do
    member { get :calendar, defaults: { format: :ics } }
  end
  resources :services, only: :index

  # Бронювання з послугами й трансфером, оплата карткою, відгук (FR-4, FR-5, FR-7, FR-8)
  resources :bookings, only: [:create, :show] do
    resource :payment, only: [:new, :create]
    resource :review, only: [:new, :create]
  end

  # Зворотний зв'язок (FR-6)
  resources :contact_messages, only: [:new, :create], path: "contacts"

  # Реєстрація, вхід, особистий кабінет (FR-1)
  get    "signup",  to: "users#new"
  post   "signup",  to: "users#create"
  get    "login",   to: "sessions#new"
  post   "login",   to: "sessions#create"
  delete "logout",  to: "sessions#destroy"
  get    "account", to: "account#show"

  # Статичні сторінки з підвалу
  get "terms",   to: "pages#terms"
  get "privacy", to: "pages#privacy"

  # Службова панель /admin (FR-2, FR-9, FR-10)
  namespace :admin do
    root "dashboard#index"
    get "calendar", to: "calendar#index"
    get "reports", to: "reports#index"
    resources :bookings, only: [:index, :new, :create, :show, :update] do
      resources :payments, only: :create
    end
    resources :houses, only: [:index, :new, :create, :edit, :update] do
      delete "photos/:photo_id", to: "houses#remove_photo", as: :photo, on: :member
    end
    resources :services, only: [:index, :new, :create, :edit, :update]
    resources :reviews, only: [:index, :update]
    resources :contact_messages, only: [:index, :show, :update]
    resources :users, only: [:index, :update] # лише для адміністратора
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
