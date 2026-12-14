# Adapter container that reformats logs

The manifest `/opt/course/design-adapter/pod.yaml` describes a Pod `metrics-app` with a
container `app` that appends lines like these to `/var/log/app/app.log` on the
`emptyDir` volume `logs`:

```
1765704000|INFO|request served
1765704002|WARN|slow response
```

A log collector only understands the format `<LEVEL>: <message>`. Extend the manifest and
create the Pod in namespace `design-adapter`:

1. Add a second (regular) container named `adapter`, image `busybox:1.36`, that mounts
   the same `logs` volume at `/logs`.
2. The adapter must **continuously** (at least every 10 seconds) convert every line of
   `/logs/app.log` into the new format and write the result to `/logs/formatted.log`,
   e.g. `INFO: request served`. The timestamp is dropped; the file must contain no raw
   `|`-separated lines.
3. Do not change the `app` container. Save your manifest back to
   `/opt/course/design-adapter/pod.yaml`.
