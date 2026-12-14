# Build and export a container image

A small application lives in `/opt/course/design-image-build/app/`.

1. Edit its `Dockerfile` so the image sets the environment variable `APP_VERSION=2.0`.
2. Build the image with **docker** (or podman) and tag it `ckad-app:2.0`.
3. Save the image as a tarball (docker-archive format) at
   `/opt/course/design-image-build/ckad-app-2.0.tar`.
4. Run a container from the image once and write its output to
   `/opt/course/design-image-build/output.txt`.

> The image is built on the local container runtime; it does not have to be pushed to a registry.
