# Prepare content with an init container

In namespace `init-ns` create a Pod named `web`:

- an **init container** named `prepare`, image `busybox:1.36`, that writes
  `<h1>Hello CKAD</h1>` to `/work/index.html`
- a container named `nginx`, image `nginx:1.27`, that serves that file
- share the file through an `emptyDir` volume named `html`, mounted at `/work`
  in `prepare` and at `/usr/share/nginx/html` in `nginx`

`curl localhost` inside the `nginx` container must return the page.
