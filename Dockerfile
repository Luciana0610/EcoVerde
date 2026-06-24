# =====================================================
# Dockerfile — EcoVerde Antioquia S.A.S.
# Imagen base: nginx:alpine (ligera y eficiente)
# Sirve la página institucional en el puerto 80
# =====================================================

FROM nginx:alpine

# Metadatos de la imagen
LABEL maintainer="Equipo ADSO"
LABEL description="Página institucional EcoVerde Antioquia S.A.S."
LABEL version="1.0"

# Eliminar la página por defecto de Nginx
RUN rm -rf /usr/share/nginx/html/*

# Copiar nuestra página web al directorio raíz de Nginx
COPY app/ /usr/share/nginx/html/

# Exponer el puerto 80 (HTTP)
EXPOSE 80

# El comando por defecto arranca Nginx en primer plano
CMD ["nginx", "-g", "daemon off;"]
