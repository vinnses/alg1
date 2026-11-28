FROM nginx:alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY dist/ /usr/share/nginx/html/
COPY content/ /usr/share/nginx/html/conteudo/
RUN chmod -R a+rX /usr/share/nginx/html
