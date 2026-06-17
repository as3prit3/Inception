FROM alpine:3.19

RUN apk update && apk add\
    nginx \
    openssl

RUN mkdir -p /etc/nginx/ssl && \
    openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/hhadhadi.key \
    -out /etc/nginx/ssl/hhadhadi.crt \
    -subj "/C=MO/L=BG/O=1337/OU=student/CN=hhadhadi.42.fr"

COPY conf/nginx.conf /etc/nginx/nginx.conf

RUN mkdir -p /var/wwww/html && \
    chmod +x /etc/nginx/nginx.conf && \
    mkdir -p /etc/nginx/ssl

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
