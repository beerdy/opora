#!/bin/bash -e

# Load secret_key_base from file if present
if [ -f .secret_key_base ]; then
  export SECRET_KEY_BASE=$(cat .secret_key_base | tr -d '\n')
fi

# If running the rails server then create or migrate existing database
if [ "${1}" == "./bin/rails" ] && [ "${2}" == "server" ]; then
  ./bin/rails db:prepare
fi

exec "${@}"
