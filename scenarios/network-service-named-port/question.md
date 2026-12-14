# Service with named target ports

Deployment `metrics-app` in namespace `network-service-named-port` runs two containers.
Their container ports are **named**: `http` (nginx, port 80) and `metrics` (a small HTTP
server, port 9100).

Create a Service named `metrics-app` (type `ClusterIP`) that selects the pods of the
Deployment and exposes **two** ports:

| Service port name | port | protocol | targetPort |
|---|---|---|---|
| `web` | `8080` | TCP | the container port **named** `http` |
| `prom` | `9100` | TCP | the container port **named** `metrics` |

`targetPort` must reference the container ports **by name**, not by number.

`http://metrics-app.network-service-named-port:8080` must return the nginx welcome page and
`http://metrics-app.network-service-named-port:9100` must return the metrics text.
