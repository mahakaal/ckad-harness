# Schedule a CronJob and trigger it manually

In namespace `cron-work` create a **CronJob** named `report`:

- schedule: every 30 minutes (`*/30 * * * *`)
- container `report`, image `busybox:1.36`, command `date`
- a new run must never start while the previous one is still running
- keep **3** successful and **1** failed finished Jobs
- pods restart on failure (`restartPolicy: OnFailure`)

Then, without waiting for the schedule, create a Job named `report-now`
**from the CronJob** and make sure it completes.
