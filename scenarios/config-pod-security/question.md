# Comply with the restricted Pod Security Standard

Namespace `psa-ns` enforces the **restricted** Pod Security Standard. The manifest
`/opt/course/config-pod-security/pod.yaml` is rejected.

Fix the manifest (keep the name `secure-app` and the image) so it complies with the
restricted profile, and create the Pod in `psa-ns`. **Do not change the namespace labels.**
