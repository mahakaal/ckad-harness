# Add a log-shipping sidecar

Deployment `orders` in namespace `sidecar-ns` writes its log to the file
`/var/log/orders/app.log` on an `emptyDir` volume named `logs`. Nobody can read
it with `kubectl logs`.

Add a **native sidecar** container to the Deployment:

- name `log-forwarder`, image `busybox:1.36`
- defined as an **init container with `restartPolicy: Always`**, so it starts before
  the app and keeps running next to it
- mounts the `logs` volume at `/var/log/orders`
- command: `tail -F /var/log/orders/app.log`

Afterwards `kubectl -n sidecar-ns logs deploy/orders -c log-forwarder` must show
the order lines. Keep the existing `app` container unchanged.
