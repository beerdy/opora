#!/bin/bash -e

# Load secret_key_base from file if present
if [ -f .secret_key_base ]; then
  export SECRET_KEY_BASE=$(cat .secret_key_base | tr -d '\n')
fi

# Run database preparation (create, migrate, seed) if in production
if [ "$RAILS_ENV" == "production" ]; then
  echo "Production environment detected. Running db:prepare..."
  ./bin/rails db:prepare
fi

exec "${@}"
