FROM nginx:alpine
LABEL maintainer="student-2500027"
COPY config/gateway.json /usr/share/nginx/html/gateway.json
EXPOSE 80
