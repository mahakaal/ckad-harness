# Service without ready endpoints

Service `inventory` in namespace `observe-readiness-fix` does not answer: it has no
ready endpoints, although the 3 pods of Deployment `inventory` are Running.

The application (nginx) listens on port `80` and its health page is `/index.html`.

Fix the **readinessProbe** of the Deployment so that it checks the health page
(HTTP GET `/index.html` on port `80`). Keep the probe (do not remove it) and do not
change the Service. All 3 pods must become ready and `http://inventory` must answer
from inside the namespace.
