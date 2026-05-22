FROM php:8.4-fpm-trixie

LABEL AUTHOR="Christian Lionel Kimbembe <christianlionel.kimbembe@sgp.fr>"

ENV APP_ENV=prod
ENV APP_DEBUG=false

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    gosu \
    unzip \
    zip \
    libicu-dev \
    libpq-dev \
    libonig-dev \
    libzip-dev \
    libxml2-dev \
    bash \
    wget \
    nano \
    iputils-ping \
    && docker-php-ext-install \
    intl \
    pdo \
    pdo_pgsql \
    pdo_mysql \
    opcache \
    mbstring \
    xml \
    && rm -rf /var/lib/apt/lists/*

# Install Xdebug and APCu
RUN pecl install xdebug \
    && docker-php-ext-enable xdebug \
    && pecl install apcu \
    && docker-php-ext-enable apcu

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Copy config templates
COPY ./docker/conf/conf.ini "$PHP_INI_DIR/php.ini"

COPY ./docker/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh


# Set working directory
WORKDIR /var/www/api

# copy project files
COPY --chown=www-data:www-data ./ops-api .

RUN composer install --no-dev --optimize-autoloader

# Mark repo as safe (useful for containers mounting host volumes)
RUN git config --global --add safe.directory /var/www/api


EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]