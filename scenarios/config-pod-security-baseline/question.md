# Pod Security Admission for a namespace

Namespace `config-pod-security-baseline` runs two pods, `legacy-agent` and `cache`.

1. Label the namespace so that Pod Security Admission
   - **enforces** the `baseline` level, version `latest`
   - **warns** about the `restricted` level, version `latest`
   - **audits** the `restricted` level, version `latest`

   (use the labels `pod-security.kubernetes.io/<mode>` and
   `pod-security.kubernetes.io/<mode>-version`).
2. Admission does not evict running pods. Delete the existing pod that **violates** the
   `baseline` level; keep the one that complies.
3. Create a Pod `web` with image `nginx:1.27` that is admitted under the new labels.

After this, a privileged pod must be rejected in the namespace.
