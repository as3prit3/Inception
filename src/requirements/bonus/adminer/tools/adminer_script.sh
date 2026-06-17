#!/bin/sh

cd /var/www
 wget https://github.com/vrana/adminer/releases/download/v4.8.1/adminer-4.8.1.php && \
    mv adminer-4.8.1.php index.php && chown -R root:root /var/www/


php82 -S [::]:8080 -t /var/www