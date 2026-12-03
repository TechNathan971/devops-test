FROM php:8.2-fpm-alpine

RUN apk add --no-cache nginx

COPY nginx.conf /etc/nginx/nginx.conf
COPY index.php /var/www/html/index.php

RUN mkdir -p /var/www/html/static

EXPOSE 8080

CMD php-fpm -D && nginx -g "daemon off;"