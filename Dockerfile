# -------------------------------
# WordPress Custom Dockerfile
# -------------------------------

# WordPress base (you can pass version via build-arg)
# Example: wordpress:6.6-php8.2-apache OR wordpress:latest
ARG WP_VERSION=latest
FROM wordpress:${WP_VERSION}

# Metadata
LABEL maintainer="damare.ananta@gmail.com" \
      description="Custom WordPress with plugin auto-install + activation (build-time baked)"

# Install WP-CLI (WordPress command-line tool)
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Set working directory to WordPress root
WORKDIR /var/www/html

# -------------------------------
# Build-time plugin installation
# -------------------------------
# Pass plugins as build args:
#   docker build --build-arg PLUGINS="classic-editor:1.6.3 jetpack" -t my-wp .
#
# Syntax:
#   plugin[:version]
#
ARG PLUGINS=""
RUN if [ -n "$PLUGINS" ]; then \
      for plugin in $PLUGINS; do \
        name=$(echo $plugin | cut -d: -f1); \
        version=$(echo $plugin | cut -s -d: -f2); \
        if [ -n "$version" ]; then \
          echo "Installing $name version $version"; \
          wp plugin install $name --version=$version --activate --allow-root; \
        else \
          echo "Installing latest $name"; \
          wp plugin install $name --activate --allow-root; \
        fi \
      done \
    ;fi

# Permissions
RUN chown -R www-data:www-data /var/www/html

# Expose Apache (WordPress)
EXPOSE 80

# Default CMD inherited from wordpress base image
