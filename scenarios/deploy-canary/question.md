# Canary release

In namespace `canary-ns`, Service `web` sends traffic to the 4 pods of Deployment
`web-stable` (image `nginx:1.26`). Release `nginx:1.27` as a **canary** that gets
about **20%** of the traffic:

- create Deployment `web-canary` with image `nginx:1.27`
- its pods must be selected by the **existing** Service `web` (do not modify the Service)
  and carry the label `track=canary`
- keep `web-stable` at its current size, so that **1 of 5** pods behind the Service is a canary
