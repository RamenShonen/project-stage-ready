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
    resources :equipment_items, only: %i[index create edit update], path: "inventory"
    resources :productions, only: %i[index show new create] do
      patch :approve_ready, on: :member
      resources :issues, only: %i[index create], controller: "production_issues" do
        patch :resolve, on: :member
      end
      resources :crew_assignments, only: %i[index create], controller: "production_assignments", path: "crew"
      resources :checklist_tasks, only: %i[index create], path: "checklist" do
        patch :complete, on: :member
      end
      resource :equipment_plan, only: :show, controller: "production_equipment", path: "equipment" do
        member do
          post "reservations", action: :reserve, as: :reserve
          patch "reservations/:reservation_id/cancel", action: :cancel_reservation, as: :cancel_reservation
          patch "reservations/:reservation_id/requirement", action: :update_reservation_requirement, as: :update_reservation_requirement
          post "rentals", action: :add_rental, as: :add_rental
          patch "rentals/:rental_id/status", action: :update_rental, as: :update_rental
          patch "rentals/:rental_id/requirement", action: :update_rental_requirement, as: :update_rental_requirement
        end
      end
    end
  end
end
