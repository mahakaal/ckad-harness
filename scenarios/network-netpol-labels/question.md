# Allow traffic without touching the policies

In namespace `np-labels-ns`, Pod `client` cannot reach Service `backend` because of
the existing NetworkPolicies.

Make `client` able to reach `http://backend` **only by changing labels on the `client`
Pod**. Do not create, modify or delete any NetworkPolicy, and do not touch `backend`.
