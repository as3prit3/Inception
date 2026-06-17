FROM alpine:3.19

RUN apk update && apk add --no-cache mariadb mariadb-client

COPY conf/mariadb-server.cnf /etc/my.cnf.d/mariadb-server.cnf

COPY tools/mariadb.sh /

RUN chmod +x /mariadb.sh 

RUN apk add --no-cache tini

EXPOSE 3366

ENTRYPOINT ["sbin/tini", "--"]

CMD ["/mariadb.sh"]