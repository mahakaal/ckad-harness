# Suspend and reschedule a CronJob

The CronJob `log-rotate` in namespace `design-cronjob-suspend` runs every minute and
floods the cluster with Jobs. Change it **in place** (do not change its image or command):

1. **Suspend** it, so no new Jobs are created.
2. Set the schedule to `30 2 * * *` interpreted in time zone `Europe/Rome`.
3. Set `startingDeadlineSeconds` to `120`.
4. Keep only `2` successful and `4` failed finished Jobs in the history.
5. Delete all Jobs that `log-rotate` has created so far.
