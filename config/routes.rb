Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resource :session, only: %i[new create destroy]
  root "organizations#index"
  resources :organizations, only: [] do
    resources :productions, only: %i[index show new create] do
      resources :crew_assignments, only: %i[index create], controller: "production_assignments", path: "crew"
      resources :checklist_tasks, only: %i[index create], path: "checklist" do
        patch :complete, on: :member
      end
    end
  end
end
