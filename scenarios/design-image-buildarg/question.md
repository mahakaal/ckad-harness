# Build an image with a build argument

The source of a small API lives in `/opt/course/design-image-buildarg/app/`. Its
`Dockerfile` declares a build argument `VERSION` that is used by a `LABEL` and an `ENV`
instruction, but the image currently **does not build**.

1. Fix the broken instruction in the `Dockerfile` so the image builds. Do **not**
   rename or add files in the `app/` folder, and keep the `ARG`, `LABEL` and `ENV` lines.
2. Build the image with **docker**, passing the build argument `VERSION=3.1`, and tag it
   **twice**: `design-image-buildarg:3.1` and `design-image-buildarg:latest`
   (both tags must point to the same image).
3. Export **only** the tag `design-image-buildarg:3.1` as a docker-archive tarball to
   `/opt/course/design-image-buildarg/api-3.1.tar`. The tarball must not contain the
   `latest` tag.

> The image is built on the local container runtime; it does not have to be pushed.
