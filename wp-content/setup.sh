#!/bin/sh
set -e

url="http://wordpress:80"
title="My Auto WP Site"
admin_user="admin"
admin_password="admin123"
admin_email="admin@example.com"

echo "🔄 Waiting for WordPress to be up..."
until curl -s "$url" >/dev/null; do
  sleep 5
done

echo "✅ WordPress is reachable. Running wp-cli setup..."

# Ensure DB is ready before running core install
until wp db check --path=/var/www/html --allow-root >/dev/null 2>&1; do
  echo "⏳ Waiting for database..."
  sleep 5
done

if ! wp core is-installed --path=/var/www/html --allow-root; then
  echo "🚀 Installing WordPress..."
  wp core install \
    --url="http://localhost:8080" \
    --title="$title" \
    --admin_user="$admin_user" \
    --admin_password="$admin_password" \
    --admin_email="$admin_email" \
    --path=/var/www/html \
    --allow-root
else
  echo "ℹ️ WordPress already installed."
fi

# Install & activate plugins
wp plugin install classic-editor wordpress-seo \
  --activate \
  --path=/var/www/html \
  --allow-root

echo "🎉 WordPress setup complete!"
echo "You can log in at: $url/wp-admin with username '$admin_user' and password '$admin_password'."