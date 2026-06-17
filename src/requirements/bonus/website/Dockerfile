FROM alpine:3.19

RUN apk update && apk add --no-cache python3

COPY ./tools/index.html /var/www/html/index.html

WORKDIR /var/www/html

RUN apk add --no-cache tini

EXPOSE 8000

ENTRYPOINT [ "/sbin/tini", "--" ]

CMD ["python3", "-m", "http.server", "8000"]