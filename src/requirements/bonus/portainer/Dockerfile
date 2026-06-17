FROM alpine:3.19

RUN apk update && apk add --no-cache curl

RUN mkdir -p /opt/portainer && \
    curl -L https://github.com/portainer/portainer/releases/download/2.27.8/portainer-2.27.8-linux-amd64.tar.gz | \
    tar -xzf - -C /opt/portainer --strip-components=1

EXPOSE 9000

CMD ["/opt/portainer/portainer"]
