# Browser demo: only hands out files; the Python runs in the visitor's browser.
FROM nginxinc/nginx-unprivileged:1.27-alpine
COPY demo/nginx.conf /etc/nginx/conf.d/default.conf
WORKDIR /usr/share/nginx/html
COPY demo/index.html demo/worker.js demo/config.js ./
COPY Datasets Datasets
COPY Scripts/*.py Scripts/
EXPOSE 8080
