# Pods keep restarting

The pods of Deployment `billing` in namespace `crash-ns` restart again and again.

Find out why and fix the Deployment so its pods stay up. The container serves
HTTP on port `80` at path `/`. Keep a liveness probe on the container.
