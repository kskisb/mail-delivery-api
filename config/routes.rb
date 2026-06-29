# frozen_string_literal: true

require Rails.root.join('lib/mail_delivery/hello_twirp')

Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get 'up' => 'rails/health#show', as: :rails_health_check

  mount MailDelivery::Hello::HelloService.new(HelloHandler.new), at: '/twirp'
end
