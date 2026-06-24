# =====================================================
# BITÁCORA DE COMANDOS — EcoVerde Antioquia
# Ejecuta cada bloque en tu terminal y captura pantalla
# =====================================================

# ── FASE 2: Preparación del entorno ─────────────────

# Crear carpeta y entrar
mkdir proyecto-ecoverde
cd proyecto-ecoverde

# Inicializar Git
git init
git config user.name "Tu Nombre"
git config user.email "tucorreo@ejemplo.com"

# Crear estructura
mkdir app evidencias

# Primer commit (después de crear los archivos)
git add .
git commit -m "feat: estructura inicial del proyecto EcoVerde"

# ── FASE 3: Construcción ─────────────────────────────

# Construir imagen Docker
docker build -t ecoverde-web:1.0 .

# Verificar imagen creada ← CAPTURA PANTALLA
docker images

# Probar contenedor individualmente
docker run -d --name prueba-web -p 8080:80 ecoverde-web:1.0

# Verificar que corre ← CAPTURA PANTALLA
docker ps

# Abrir navegador en http://localhost:8080 ← CAPTURA PANTALLA

# Detener contenedor de prueba
docker stop prueba-web
docker rm prueba-web

# Commit de los archivos Docker
git add Dockerfile app/index.html
git commit -m "feat: agregar Dockerfile y página institucional HTML"

# ── FASE 4: Docker Compose ───────────────────────────

# Levantar el entorno completo ← CAPTURA PANTALLA
docker compose up --build -d

# Ver contenedores corriendo ← CAPTURA PANTALLA
docker ps

# Ver volúmenes creados ← CAPTURA PANTALLA
docker volume ls

# Ver redes creadas ← CAPTURA PANTALLA
docker network ls

# Ver logs del servicio web
docker logs ecoverde-web

# Abrir navegador:
#   Página web  → http://localhost:8080  ← CAPTURA PANTALLA
#   Portainer   → http://localhost:9000  ← CAPTURA PANTALLA

# Commit final
git add compose.yml README.md evidencias/
git commit -m "feat: agregar compose.yml con dos servicios y README técnico"
git commit -m "docs: agregar evidencias del proceso"

# ── FASE 5: Verificación final ───────────────────────

# Historial de commits ← CAPTURA PANTALLA
git log --oneline

# Estado del repositorio
git status

# Inspeccionar la red
docker network inspect ecoverde-net

# Inspeccionar el volumen
docker volume inspect ecoverde-logs

# ── FASE 6: CI/CD con GitHub Actions ─────────────────

# Subir el repositorio a GitHub (una sola vez)
git remote add origin https://github.com/tu-usuario/proyecto-ecoverde.git
git branch -M main
git push -u origin main

# El workflow .github/workflows/pipeline.yml se ejecuta
# automaticamente al hacer push a main.
# Verificar en GitHub: pestaña "Actions" ← CAPTURA PANTALLA

git add .github/workflows/pipeline.yml
git commit -m "ci: agregar pipeline de GitHub Actions para build y validacion"
git push

# ── FASE 7: Kubernetes ───────────────────────────────

# Construir la imagen referenciada en el Deployment
docker build -t ecoverde-web:1.0 .

# Aplicar manifiestos (si hay clúster local: minikube, kind o Docker Desktop)
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml

# Verificar recursos creados ← CAPTURA PANTALLA
kubectl get deployments
kubectl get pods
kubectl get services

git add k8s/
git commit -m "feat: agregar manifiestos de Kubernetes (deployment y service)"

# ── FASE 8: Infraestructura como Código (Terraform) ──

cd iac
terraform init
terraform fmt
terraform validate
terraform plan
terraform apply   # escribir "yes" cuando se solicite confirmacion

# Verificar archivo generado ← CAPTURA PANTALLA
ls
cat infra-ecoverde-generada.txt
cd ..

git add iac/
git commit -m "feat: agregar configuracion de IaC con Terraform"

# ── FASE 9: Observabilidad ───────────────────────────

# Logs y metricas en Docker
docker logs ecoverde-web
docker stats ecoverde-web

# Logs en Docker Compose
docker compose logs -f web

# Logs, eventos y metricas en Kubernetes
kubectl logs deployment/ecoverde-web
kubectl get events --sort-by=.metadata.creationTimestamp
kubectl top pods

git add observabilidad/
git commit -m "docs: agregar evidencias e interpretacion de logs y metricas"
git push

# ── FASE 10: Cierre del producto final ───────────────

# Verificar historial completo (minimo 5 commits) ← CAPTURA PANTALLA
git log --oneline

# Bajar el entorno local al finalizar
docker compose down

