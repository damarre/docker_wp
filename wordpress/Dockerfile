FROM wordpress:php8.2-apache

# ---------------------------------------------------
# Install WP-CLI (global binary)
# ---------------------------------------------------
RUN curl -o /usr/local/bin/wp https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x /usr/local/bin/wp

# ---------------------------------------------------
# Increase PHP limits (CLI + Apache)
# ---------------------------------------------------
RUN mkdir -p /usr/local/etc/php/conf.d \
    && echo "memory_limit = 512M" > /usr/local/etc/php/conf.d/custom.ini \
    && echo "upload_max_filesize = 64M" >> /usr/local/etc/php/conf.d/custom.ini \
    && echo "post_max_size = 64M" >> /usr/local/etc/php/conf.d/custom.ini

# ---------------------------------------------------
# Install MySQL client tools + less (pager for wp-cli)
# ---------------------------------------------------
RUN apt-get update \
    && apt-get install -y default-mysql-client less unzip \
    && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------
# Copy setup script
# ---------------------------------------------------
COPY setup.sh /setup.sh
RUN chmod +x /setup.sh

# ---------------------------------------------------
# Optional: Pre-install plugins/themes at build time
# ---------------------------------------------------
# Example: install WooCommerce + Twenty Twenty-Four theme
# These will land in /var/www/html/wp-content
# Uncomment or add more as needed
# RUN wp plugin install woocommerce --activate --allow-root --path=/var/www/html \
#     && wp theme install twentytwentyfour --activate --allow-root --path=/var/www/html

# ---------------------------------------------------
# Entrypoint + default CMD
# ---------------------------------------------------
ENTRYPOINT ["/setup.sh"]
CMD ["apache2-foreground"]
