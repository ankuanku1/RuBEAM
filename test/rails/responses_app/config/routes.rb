Rails.application.routes.draw do
  resources :notes, only: %i[index show new]
  get "/quiet", to: "notes#quiet"
  get "/links", to: "notes#links"
end
