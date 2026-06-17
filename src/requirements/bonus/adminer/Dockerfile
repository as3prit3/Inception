FROM alpine:3.19

RUN     apk update && \
                apk upgrade && \
                apk add --no-cache php${PHP_VERSION} \
        php${PHP_VERSION}-common \
        php${PHP_VERSION}-session \
        php${PHP_VERSION}-iconv \
        php${PHP_VERSION}-gd \
        php${PHP_VERSION}-curl \
        php${PHP_VERSION}-xml \
        php${PHP_VERSION}-mysqli \
                php${PHP_VERSION}-imap \
                php${PHP_VERSION}-cgi \
                php${PHP_VERSION}-pdo \
                php${PHP_VERSION}-pdo_mysql \
                php${PHP_VERSION}-soap \
                php${PHP_VERSION}-posix \
                php${PHP_VERSION}-gettext \
                php${PHP_VERSION}-ldap \
                php${PHP_VERSION}-ctype \
                php${PHP_VERSION}-dom \
                php${PHP_VERSION}-simplexml \
                wget

COPY tools/adminer_script.sh /adminer_script.sh

RUN mkdir -p /var/www/html

RUN chmod +x /adminer_script.sh

RUN apk add --no-cache tini

EXPOSE 8080

ENTRYPOINT ["sbin/tini", "--"]

CMD [ "/adminer_script.sh" ]