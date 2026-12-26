Rails.application.routes.draw do
  resources :notes, only: %i[index show new]
  get "/quiet", to: "notes#quiet"
end
