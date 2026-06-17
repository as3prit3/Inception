FROM alpine:3.19

RUN apk update && apk add \
    curl \
    php82 \
    php82-fpm \
    php82-mysqli \
    php82-phar \
    php82-mbstring \
    php82-json \
    php82-curl \
    php82-dom \
    php82-exif \
    php82-fileinfo \
    php82-openssl \
    php82-xml \
    php82-zip \
    mariadb-client \
    php82-tokenizer \
    php82-simplexml


RUN mkdir -p /var/www/html

RUN echo "memory_limit=512M" > /etc/php82/conf.d/memory-limit.ini

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar && \
    chmod +x wp-cli.phar && \
    mv wp-cli.phar /usr/local/bin/wp

COPY tools/wordpress-entrypoint.sh /

RUN chmod +x /wordpress-entrypoint.sh

EXPOSE 9000

CMD ["/wordpress-entrypoint.sh"]