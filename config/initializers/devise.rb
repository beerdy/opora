# frozen_string_literal: true

Devise.setup do |config|
  # The e-mail address that mail will be sent from.
  config.mailer_sender = 'please-change-me@example.com'

  # The ORM that will be used.
  require 'devise/orm/active_record'
  # config.orm = :active_record

  # Case sensitivity of authentication keys.
  config.case_insensitive_keys = [:email]

  # Strip whitespace from authentication keys.
  config.strip_whitespace_keys = [:email]

  # The number of authentication attempts before locking an account.
  config.maximum_attempts = 20

  # The strategy used to unlock an account.
  config.unlock_strategy = :both

  # The time interval to unlock an account.
  config.unlock_in = 1.hour

  # The formats for authentication in the router.
  config.router_name = :main_app

  # The default scope for Devise.
  config.default_scope = :user

  # The secret key used by Devise.
  config.secret_key = 'a_very_long_and_secure_secret_key_that_you_should_change'

  # ==> Mailer Configuration
  # Configure the mailer method to be used by Devise.
  config.mailer = 'Devise::Mailer'

  # ==> Scopes configuration
  # Turn scoped views on. Before rendering a view, Devise will check if
  # an "app/views/devise" directory exists with a directory named after
  # the scope being used. If so, it will use that directory as the view
  # path.
  config.scoped_views = false
end
