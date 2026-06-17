FROM alpine:3.19

RUN apk update && \
    apk add --no-cache vsftpd

COPY tools/vsftpd.conf etc/vsftpd/vsftpd.conf 

COPY tools/ftp-entrypoint.sh /ftp-entrypoint.sh

RUN chmod +x /ftp-entrypoint.sh

RUN apk add --no-cache tini

EXPOSE 21 21000-21010

ENTRYPOINT [ "sbin/tini", "--" ]

CMD ["/ftp-entrypoint.sh"]