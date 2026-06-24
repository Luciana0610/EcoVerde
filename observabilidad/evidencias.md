# Observabilidad — EcoVerde Antioquia S.A.S.

Este documento registra la aplicación de comandos básicos de observabilidad
(logs y métricas) sobre los servicios del proyecto EcoVerde, en Docker,
Docker Compose y Kubernetes.

---


## 1. Observabilidad en Docker

Comandos ejecutados sobre el contenedor `ecoverde-web`:

```bash
docker ps
docker logs ecoverde-web
docker logs -f ecoverde-web
docker stats ecoverde-web
```

**Qué responde cada señal:**

| Señal    | Pregunta que responde         | Ejemplo en EcoVerde                              |
| -------- | ------------------------------ | ------------------------------------------------- |
| Logs     | ¿Qué ocurrió?                  | Solicitudes HTTP al servir `index.html` por Nginx |
| Métricas | ¿Cuánto consume / cómo se comporta? | % de CPU y memoria usados por `ecoverde-web`  |

**Interpretación esperada:** al abrir `http://localhost:8080` en el navegador,
`docker logs ecoverde-web` debe mostrar las peticiones GET recibidas por
Nginx con su código de respuesta (200 para la carga correcta de la página).
`docker stats ecoverde-web` debe mostrar un consumo de CPU y memoria bajo,
dado que Nginx en Alpine es una imagen ligera.

> **Evidencia a capturar:** pantallazo de `docker logs ecoverde-web` y de
> `docker stats ecoverde-web` con el contenedor en ejecución. Guardar como
> `evidencias/logs-metricas-docker.png`.

---

## 2. Observabilidad en Docker Compose

Con el entorno completo levantado (`web` + `portainer`):

```bash
docker compose up -d
docker compose ps
docker compose logs
docker compose logs -f web
```

**Interpretación esperada:** `docker compose logs -f web` permite seguir en
tiempo real las solicitudes que llegan al servicio `web`, útil para detectar
errores 404 o problemas de carga de recursos estáticos (CSS, fuentes).

> **Evidencia a capturar:** pantallazo de `docker compose logs -f web`
> generando tráfico desde el navegador. Guardar como
> `evidencias/logs-compose.png`.

---

## 3. Observabilidad en Kubernetes

Una vez aplicados los manifiestos `k8s/deployment.yaml` y `k8s/service.yaml`:

```bash
kubectl get pods
kubectl get deployments
kubectl logs deployment/ecoverde-web
kubectl get events --sort-by=.metadata.creationTimestamp
kubectl top pods
```

**Interpretación esperada:**

- `kubectl get pods` debe mostrar 2 Pods en estado `Running` (las 2 réplicas
  declaradas en el Deployment).
- `kubectl logs deployment/ecoverde-web` agrega los logs de Nginx de los Pods
  del Deployment.
- `kubectl get events` permite ver eventos como creación de Pods, scheduling
  y reinicios si ocurrieran.
- `kubectl top pods` depende de que el clúster tenga **Metrics Server**
  instalado. Si no está disponible, el comando devuelve un error indicando
  que el servidor de métricas no se encuentra, lo cual también es una
  evidencia válida: demuestra que se comprende el requisito técnico aunque
  el ambiente no lo tenga habilitado.

> **Evidencia a capturar:** pantallazo de `kubectl get pods`,
> `kubectl logs deployment/ecoverde-web` y el resultado (exitoso o el error
> esperado) de `kubectl top pods`. Guardar como
> `evidencias/kubectl-get-pods.png` y `evidencias/logs-metricas-k8s.png`.

---

## 4. Relación con la reducción de deuda técnica

Antes de este producto, EcoVerde desplegaba manualmente sin trazabilidad de
qué ocurría en producción. Con logs y métricas centralizados por contenedor
y por Pod, el equipo puede:

- Detectar errores (HTTP 5xx, caídas del servicio) sin acceso manual al
  servidor.
- Verificar consumo de recursos antes de que se conviertan en incidentes.
- Tomar decisiones de escalado (por ejemplo, aumentar réplicas en el
  Deployment) basadas en datos reales y no en suposiciones.

Esto reduce la deuda técnica al reemplazar el "no sabemos qué pasa en
producción" por señales documentadas, versionadas junto con el resto de la
infraestructura como código.
