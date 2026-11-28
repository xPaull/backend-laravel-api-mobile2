FROM php:8.3-cli

# Instal dependensi sistem & ekstensi PHP yang dibutuhkan Laravel + Modul 12 (GD WebP & MySQL)
RUN apt-get update && apt-get install -y \
    git unzip curl ca-certificates \
    libpng-dev libjpeg62-turbo-dev libwebp-dev libfreetype6-dev \
    libzip-dev libonig-dev libxml2-dev \
    && docker-php-ext-configure gd --with-freetype --with-jpeg --with-webp \
    && docker-php-ext-install -j$(nproc) pdo_mysql gd mbstring zip bcmath opcache \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

# Instal Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html

# Salin semua file proyek Laravel
COPY . .

# Instal dependensi produksi Laravel
RUN composer install --no-dev --optimize-autoloader --no-interaction

# Pastikan izin folder storage & cache aman
RUN mkdir -p storage/framework/cache storage/framework/sessions storage/framework/views storage/app/public/profiles bootstrap/cache \
    && chmod -R 775 storage bootstrap/cache

EXPOSE 10000

# Saat container start: buat symlink storage, jalankan migrasi, lalu jalankan server Laravel
CMD php artisan storage:link || true && php artisan migrate --force && php artisan serve --host=0.0.0.0 --port=${PORT:-10000}