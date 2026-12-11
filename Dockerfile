# Build frontend assets
FROM node:22-bookworm-slim AS frontend

WORKDIR /app

COPY . .

RUN npm ci
RUN npm run build

# Laravel application
FROM php:8.5-cli-bookworm

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    unzip \
    libzip-dev \
    libpng-dev \
    && docker-php-ext-install zip bcmath gd \
    && rm -rf /var/lib/apt/lists/*

# Install Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /app

COPY . .

# Install PHP dependencies
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Copy compiled frontend assets
COPY --from=frontend /app/public/build /app/public/build

# Prepare directories
RUN chmod -R 775 storage bootstrap/cache

# Fix Windows line endings
RUN sed -i 's/\r$//' start.sh

EXPOSE 10000

CMD ["sh", "start.sh"]