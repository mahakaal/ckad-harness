# Fix a broken Service

In namespace `svcfix-ns`, Service `inventory` should send traffic to the pods of
Deployment `inventory` (nginx on port 80), but requests to
`http://inventory.svcfix-ns` time out.

Fix the **Service** (not the Deployment) so that it works on port 80.
