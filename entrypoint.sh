#!/bin/bash
set -e

# Remove old server PID
rm -f tmp/pids/server.pid

# Wait for DB to be ready
until pg_isready -h ${DB_HOST:-db} -p 5432 -U ${DB_USER:-postgres}; do
  echo "Waiting for database..."
  sleep 2
done

# Create DB if missing
bundle exec rails db:create db:migrate 2>/dev/null || true

# Run Spree install only if first time
bundle exec rails spree:install --auto-accept

# Create admin user if not exists
bundle exec rails runner "Spree::User.find_or_create_by!(email: ENV['SPREE_ADMIN_EMAIL'] || 'spree@example.com') { |u| u.password = ENV['SPREE_ADMIN_PASSWORD'] || 'spree123'; u.spree_roles << Spree::Role.find_or_create_by(name: 'admin') }"

# Start Rails server
bundle exec rails s -b 0.0.0.0 -p 3000