# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/stimulus", to: "stimulus.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "@hotwired/turbo", to: "turbo.js"
pin "@hotwired/turbo-rails", to: "turbo-rails.js"
pin "glightbox", to: "glightbox.min.js"
