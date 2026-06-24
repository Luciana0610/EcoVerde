# 🌿 EcoVerde Antioquia S.A.S. — Entorno Dockerizado

> **Producto integrador ADSO** | Despliegue web institucional con Docker, Git y DevOps

---

## 📋 Descripción del proyecto

Este repositorio contiene el entorno Dockerizado para publicar la página web institucional de **EcoVerde Antioquia S.A.S.**, microempresa dedicada a:
- Mantenimiento de zonas verdes
- Diseño de jardines
- Suministro de materiales para construcción

El entorno resuelve los problemas de inconsistencia entre ambientes, configuraciones manuales y falta de reproducibilidad que enfrentaba la empresa.

---

## 🧱 Estructura del proyecto

```
proyecto-ecoverde/
├── README.md                      ← Este archivo
├── Dockerfile                     ← Imagen propia basada en nginx:alpine
├── compose.yml                    ← Orquestación con dos servicios
├── app/
│   └── index.html                 ← Página web institucional
├── .github/
│   └── workflows/
│       └── pipeline.yml           ← CI/CD con GitHub Actions
├── k8s/
│   ├── deployment.yaml            ← Deployment de Kubernetes (2 réplicas)
│   └── service.yaml               ← Service de Kubernetes (NodePort)
├── iac/
│   └── main.tf                    ← Infraestructura como Código (Terraform)
├── observabilidad/
│   └── evidencias.md              ← Bitácora e interpretación de logs/métricas
└── evidencias/                    ← Capturas de pantalla y logs
    └── bitacora-comandos.sh       ← Bitácora general de comandos ejecutados
```

---

## ⚙️ Requisitos previos

| Herramienta | Versión mínima |
|-------------|---------------|
| Docker      | 24.x          |
| Docker Compose | v2.x (integrado en Docker) |
| Git         | 2.x           |

---

## 🚀 Instrucciones de despliegue

### 1. Clonar el repositorio

```bash
git clone https://github.com/tu-usuario/proyecto-ecoverde.git
cd proyecto-ecoverde
```

### 2. Construir y levantar el entorno

```bash
docker compose up --build -d
```

### 3. Verificar en el navegador

| Servicio     | URL                        |
|--------------|----------------------------|
| Página web   | http://localhost:8080      |
| Portainer    | http://localhost:9000      |

### 4. Detener el entorno

```bash
docker compose down
```

---

## 🐳 Detalle de componentes Docker

### Dockerfile

```dockerfile
FROM nginx:alpine
LABEL maintainer="Equipo ADSO"
RUN rm -rf /usr/share/nginx/html/*
COPY app/ /usr/share/nginx/html/
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

**¿Qué hace?**
- Parte de la imagen oficial `nginx:alpine` (pequeña y segura)
- Elimina el contenido por defecto de Nginx
- Copia nuestra página HTML al directorio raíz del servidor
- Expone el puerto 80 y arranca Nginx en primer plano

---

### compose.yml — Servicios

| Servicio     | Imagen                       | Puerto local | Función                          |
|--------------|------------------------------|-------------|----------------------------------|
| `web`        | Construida con Dockerfile    | 8080        | Sirve la página institucional    |
| `portainer`  | portainer/portainer-ce       | 9000        | Panel visual de gestión Docker   |

---

### Volúmenes

| Nombre            | Montado en                   | Propósito                      |
|-------------------|------------------------------|-------------------------------|
| `ecoverde-logs`   | `/var/log/nginx` (web)       | Persistencia de logs de acceso |
| `portainer-data`  | `/data` (portainer)          | Persistencia del panel Portainer |

---

### Red

| Nombre          | Driver  | Propósito                                   |
|-----------------|---------|---------------------------------------------|
| `ecoverde-net`  | bridge  | Comunicación interna entre los servicios    |

---

## 🔧 Comandos útiles

```bash
# Ver estado de los contenedores
docker ps

# Ver imágenes construidas
docker images

# Ver volúmenes
docker volume ls

# Ver redes
docker network ls

# Ver logs del servicio web
docker logs ecoverde-web

# Ver historial de commits
git log --oneline

# Ver estado del repositorio
git status

# Levantar con logs en consola (sin -d)
docker compose up --build

# Reconstruir solo la imagen web
docker compose build web
```

---

## 📂 Control de versiones — Git

Este proyecto usa Git para versionar todos los cambios. Convención de commits:

```
feat: nueva funcionalidad
fix:  corrección de error
docs: cambio en documentación
chore: tareas de mantenimiento
```

**Ejemplo de flujo:**

```bash
git init
git add .
git commit -m "feat: estructura inicial del proyecto"

# Luego de cambios:
git add Dockerfile compose.yml
git commit -m "feat: agregar Dockerfile y compose.yml"
```

---

## 🔄 Enfoque DevOps aplicado

| Práctica DevOps               | Implementación en este proyecto                        |
|-------------------------------|--------------------------------------------------------|
| Infraestructura como código   | Dockerfile y compose.yml versionados en Git            |
| Entornos reproducibles        | `docker compose up` levanta todo en cualquier máquina  |
| Control de versiones          | Git con historial de commits                           |
| Eliminación de deuda técnica  | Sin configuraciones manuales ni dependencias implícitas|
| Separación de servicios       | Cada contenedor tiene una sola responsabilidad         |
| Persistencia de datos         | Volúmenes Docker para logs y datos de Portainer        |
| Comunicación entre servicios  | Red bridge personalizada `ecoverde-net`                |

---

## ⚙️ CI/CD con GitHub Actions

El workflow `.github/workflows/pipeline.yml` se ejecuta automáticamente en
cada `push` a `main` (y también puede dispararse manualmente con
`workflow_dispatch`). Realiza:

1. Descarga del código del repositorio.
2. Construcción de la imagen Docker (`docker build`).
3. Ejecución de un contenedor de prueba y verificación de que el sitio
   responde con código HTTP 200.
4. Revisión de logs del contenedor.
5. Limpieza del contenedor de prueba al finalizar.

Esto garantiza que ningún cambio llega a `main` sin haber sido validado
automáticamente, reemplazando la verificación manual que existía antes.

---

## ☸️ Manifiestos de Kubernetes

En la carpeta `k8s/` se declara el estado deseado de la aplicación como
infraestructura versionada:

| Archivo | Contenido |
|---------|-----------|
| `deployment.yaml` | Deployment `ecoverde-web` con 2 réplicas, límites de CPU/memoria y *health checks* (`readinessProbe` / `livenessProbe`) |
| `service.yaml` | Service `ecoverde-web-service` tipo `NodePort`, que expone el Deployment en el puerto `30080` |

Aplicación de los manifiestos (si se cuenta con clúster local como
minikube, kind o Docker Desktop Kubernetes):

```bash
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl get deployments
kubectl get pods
kubectl get services
```

---

## 🏗️ Infraestructura como Código (IaC)

En `iac/main.tf` se usa Terraform como herramienta didáctica de IaC, con el
proveedor `local` (no requiere nube ni costos). Declara un recurso
`local_file` que documenta la infraestructura del proyecto de forma
versionable y repetible.

```bash
cd iac
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply
```

---

## 📊 Observabilidad

La carpeta `observabilidad/evidencias.md` documenta la aplicación de
comandos de logs y métricas sobre los tres niveles del proyecto:

- **Docker:** `docker logs ecoverde-web`, `docker stats ecoverde-web`
- **Docker Compose:** `docker compose logs -f web`
- **Kubernetes:** `kubectl logs deployment/ecoverde-web`, `kubectl get events`, `kubectl top pods`

Incluye la interpretación de cada señal y qué pregunta responde (¿qué
ocurrió? / ¿cuánto consume o cómo se comporta?).

---

## 🩹 Reducción de deuda técnica y trazabilidad

| Antes (manual) | Ahora (con este producto) |
|-----------------|----------------------------|
| Despliegues manuales sin registro | Pipeline de CI/CD que valida cada cambio antes de integrarlo |
| Sin trazabilidad de cambios | Historial de commits en Git + workflow de GitHub Actions ejecutado en cada push |
| Entornos inconsistentes entre máquinas | `Dockerfile` + `compose.yml` + manifiestos de Kubernetes reproducen el mismo entorno en cualquier lugar |
| Sin forma de saber qué ocurre en producción | Observabilidad documentada: logs y métricas en Docker, Compose y Kubernetes |
| Infraestructura definida "a mano" | IaC con Terraform (`iac/main.tf`) versionada junto al código |

Esta combinación reduce la deuda técnica de EcoVerde porque cada cambio
queda documentado, cada despliegue es repetible y cada incidente puede
diagnosticarse con evidencia real en lugar de suposiciones.

---

## 📸 Evidencias

Las capturas de pantalla y logs se encuentran en la carpeta `/evidencias/`:

- `docker-images.png` — Salida de `docker images`
- `docker-ps.png` — Salida de `docker ps`
- `docker-volume-ls.png` — Salida de `docker volume ls`
- `docker-network-ls.png` — Salida de `docker network ls`
- `git-log.png` — Salida de `git log --oneline`
- `web-navegador.png` — Página en el navegador
- `compose-up.png` — Salida de `docker compose up`
- `actions.png` — Workflow de GitHub Actions ejecutado correctamente
- `kubectl-get-pods.png` — Salida de `kubectl get pods` y `kubectl get services`
- `logs-metricas-docker.png` — Logs y `docker stats` del servicio web
- `logs-metricas-k8s.png` — Logs y métricas (o el error de Metrics Server) en Kubernetes
- `terraform-apply.png` — Salida de `terraform plan` / `terraform apply` en `iac/`

---

## 🎤 Sustentación corta del producto

Puntos a explicar en la sustentación oral del producto final:

1. **Problema de EcoVerde:** despliegues manuales, sin trazabilidad, entornos
   inconsistentes y sin observabilidad.
2. **Solución entregada:** página institucional contenedorizada con Docker,
   orquestada con Compose, desplegable también en Kubernetes, con
   infraestructura declarada como código (Terraform) y un pipeline de CI/CD
   en GitHub Actions.
3. **Cómo se reduce la deuda técnica:** automatización (CI/CD), reproducibilidad
   (Docker/Compose/K8s/IaC) y visibilidad (logs y métricas documentados).
4. **Demostración en vivo:** levantar el entorno con `docker compose up -d`,
   mostrar la página en el navegador, mostrar logs (`docker logs`), mostrar
   el workflow ejecutado en GitHub Actions y, si hay clúster disponible,
   aplicar los manifiestos de Kubernetes.

---

## 👥 Equipo

| Rol           | Nombre         |
|---------------|----------------|
| Aprendiz ADSO | (Tu nombre)    |
| Ficha         | (Tu ficha)     |
| Instructor    | (Nombre)       |

---

*Proyecto desarrollado como parte del programa ADSO — SENA 2024*
