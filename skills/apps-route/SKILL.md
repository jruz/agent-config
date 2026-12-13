---
name: apps-route
description: Manage private HTTPS app routes. Use when creating, listing, updating, or deleting routes for MacBook or Minisforum apps.
---

# Apps Route

Apps Route gives apps on the MacBook or Minisforum a private HTTPS address at `https://<name>.jruz.mini`. Routes persist until deleted.

Management endpoint: `https://apps-route.jruz.mini`.

| Method | Path       | Purpose                   |
| ------ | ---------- | ------------------------- |
| GET    | `/`        | List routes.              |
| POST   | `/`        | Create or update a route. |
| DELETE | `/`        | Delete a route.           |
| GET    | `/healthz` | Check service health.     |

Create or update a route:

```nu
http post --content-type application/json https://apps-route.jruz.mini/ {
    name: demo
    host: macbook
    port: 3000
}
```

The host is `macbook` or `minisforum`. The port is between 1 and 65535. A successful write returns HTTP 204.

List routes:

```nu
http get https://apps-route.jruz.mini/
```

Delete a route:

```nu
http delete --content-type application/json --data {name: demo} https://apps-route.jruz.mini/
```
