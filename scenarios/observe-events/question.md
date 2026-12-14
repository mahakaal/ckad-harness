# Find the cause in the events

The pod of Deployment `reporter` in namespace `observe-events` never starts.

1. Find the **Warning event** that explains why. Write its **reason** (the single word
   in the `REASON` column, e.g. `BackOff`) to `/opt/course/observe-events/reason.txt`.
2. The event message names an object that does not exist. Write the **name** of that
   object to `/opt/course/observe-events/missing.txt`.
3. Fix the root cause **without changing the Deployment**: create the missing object
   in namespace `observe-events` as a **Secret** with the key `api-token` and the value
   `ckad-2026`.

The Deployment must then have 1 available replica.
