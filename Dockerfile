FROM nginx:alpine

# On remplace la conf par défaut par la nôtre
COPY nginx.conf /etc/nginx/conf.d/default.conf

# On copie la page web
COPY index.html /usr/share/nginx/html/index.html

EXPOSE 80
