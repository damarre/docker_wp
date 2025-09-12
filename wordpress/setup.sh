#!/bin/bash
set -e

WP_PATH="/var/www/html"

echo "⬇️ Checking WordPress core..."
if [ ! -f "$WP_PATH/wp-settings.php" ]; then
  wp core download \
    --path=$WP_PATH \
    --allow-root \
    --force
  echo "✅ WordPress core downloaded."
else
  echo "ℹ️ WordPress core already exists. Skipping download."
fi

echo "⚙️ Checking wp-config.php..."
if [ ! -f "$WP_PATH/wp-config.php" ]; then
  wp config create \
    --path=$WP_PATH \
    --dbname=$WORDPRESS_DB_NAME \
    --dbuser=$WORDPRESS_DB_USER \
    --dbpass=$WORDPRESS_DB_PASSWORD \
    --dbhost=$WORDPRESS_DB_HOST \
    --allow-root \
    --skip-check 
  echo "✅ wp-config.php generated."
else
  echo "ℹ️ wp-config.php already exists. Skipping."
fi

echo "🔄 Waiting for DB connection..."
# Wait until MySQL responds to ping
until mysqladmin ping -h"${WORDPRESS_DB_HOST%%:*}" --silent --skip-ssl; do
  echo "⏳ DB not ready yet (ping)..."
  sleep 3
done

# Wait until user can actually log in
until mysql -h"${WORDPRESS_DB_HOST%%:*}" \
  -u"$WORDPRESS_DB_USER" \
  -p"$WORDPRESS_DB_PASSWORD" \
  --skip-ssl \
  "$WORDPRESS_DB_NAME" -e "SELECT 1;" >/dev/null 2>&1; do
  echo "⏳ DB not ready yet (login)..."
  sleep 3
done
echo "✅ DB connection established."

echo "🚀 Checking WordPress install..."
if ! wp core is-installed --path=$WP_PATH --allow-root; then
  wp core install \
    --path=$WP_PATH \
    --url="${WP_SITE_URL}" \
    --title="${WP_SITE_TITLE}" \
    --admin_user="${WP_ADMIN_USER}" \
    --admin_password="${WP_ADMIN_PASSWORD}" \
    --admin_email="${WP_ADMIN_EMAIL}" \
    --skip-email \
    --allow-root
  echo "🎉 WordPress installed successfully."
else
  echo "ℹ️ WordPress already installed. Skipping."
fi

# echo "📦 Installing plugins..."
# if [ -n "$WP_PLUGINS" ]; then
#   for plugin in $WP_PLUGINS; do
#     if ! wp plugin is-installed "$plugin" --path=$WP_PATH --allow-root; then
#       wp plugin install "$plugin" --activate --path=$WP_PATH --allow-root|| true
#       echo "✅ Plugin $plugin installed."
#     else
#       echo "ℹ️ Plugin $plugin already installed."
#     fi
#   done
# else
#   echo "ℹ️ No plugins specified in WP_PLUGINS env var."
# fi

echo "📦 Installing & activating plugins..."
if [ -n "$WP_PLUGINS" ]; then
  for plugin in $WP_PLUGINS; do
    if ! wp plugin is-installed "$plugin" --path=$WP_PATH --allow-root; then
      wp plugin install "$plugin" --path=$WP_PATH --allow-root || true
      echo "✅ Plugin $plugin installed."
    else
      echo "ℹ️ Plugin $plugin already installed."
    fi

    # Always activate the plugin
    if ! wp plugin is-active "$plugin" --path=$WP_PATH --allow-root; then
      wp plugin activate "$plugin" --path=$WP_PATH --allow-root || true
      echo "✅ Plugin $plugin activated."
    else
      echo "ℹ️ Plugin $plugin already active."
    fi

    # Special step for WooCommerce: import sample products
    if [ "$plugin" = "woocommerce" ]; then
      echo "📦 WooCommerce detected → importing sample products..."

      # Make sure the WP Importer is available
      if ! wp plugin is-installed wordpress-importer --path=$WP_PATH --allow-root; then
        wp plugin install wordpress-importer --activate --path=$WP_PATH --allow-root
      fi

      SAMPLE_XML="$WP_PATH/wp-content/plugins/woocommerce/sample-data/sample_products.xml"

      if [ -f "$SAMPLE_XML" ]; then
        wp import "$SAMPLE_XML" --authors=create --path=$WP_PATH --allow-root || true
        echo "✅ WooCommerce sample products imported."
      else
        echo "⚠️ Sample products file not found: $SAMPLE_XML"
      fi
    fi
  done
else
  echo "ℹ️ No plugins specified in WP_PLUGINS env var."
fi



echo "🎨 Installing themes..."
if [ -n "$WP_THEMES" ]; then
  for theme in $WP_THEMES; do
    if ! wp theme is-installed "$theme" --path=$WP_PATH --allow-root; then
      wp theme install "$theme" --activate --path=$WP_PATH --allow-root || true
      echo "✅ Theme $theme installed."
    else
      echo "ℹ️ Theme $theme already installed."
    fi
  done
else
  echo "ℹ️ No themes specified in WP_THEMES env var."
fi

echo "✅ Setup complete. Starting Apache..."
exec apache2-foreground
