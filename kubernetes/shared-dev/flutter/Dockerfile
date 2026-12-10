FROM nginx/nginx-unprivileged:stable-alpine

USER root

RUN apk upgrade --no-cache \
    busybox \
    busybox-binsh \
    ssl_client

COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY build/web/ /usr/share/nginx/html/

USER 101

EXPOSE 8080
