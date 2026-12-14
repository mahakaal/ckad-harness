#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-ingress-tls

# Static self-signed certificate for portal.ckad.local (valid 100 years)
TMP=$(mktemp -d)
cat > "$TMP/tls.crt" <<'PEM'
-----BEGIN CERTIFICATE-----
MIIC3TCCAcWgAwIBAgIJAMFpPYH/f31uMA0GCSqGSIb3DQEBCwUAMBwxGjAYBgNV
BAMMEXBvcnRhbC5ja2FkLmxvY2FsMCAXDTI2MTIxMzIzNTYzMloYDzIxMjYxMTE5
MjM1NjMyWjAcMRowGAYDVQQDDBFwb3J0YWwuY2thZC5sb2NhbDCCASIwDQYJKoZI
hvcNAQEBBQADggEPADCCAQoCggEBALjSIJgzTykOPk3Saa1fFAwQF1evRQQgp4Vv
BZZ7GZ3VV56UaQkYpS4EMgZdQEGpjLypXowfW5oaIamkDQCnO8+aTxQJgZUTt0S5
qOAGehK9S8QUu32s7aaAGCvBUElgBVDgt69f+7LBPlkrvrWXdAE9mrzRVdmAwvdC
HTh0i2x/04KJIbUBGlUE0wuizhSf/wr2vUz/LRlhRIeflMNG4WvAnnMT3Z0GfuMJ
wLHlBR4VQkXLXsMwKleNHL95KdZ3L9SNxkAHKanF67bw7Qb/NTYkOk4jPKNfMe9F
K3AkfqXnXHqpbBpHWdaKHng+v8fbOsXCZJKLyeAEJbyelyhiLs0CAwEAAaMgMB4w
HAYDVR0RBBUwE4IRcG9ydGFsLmNrYWQubG9jYWwwDQYJKoZIhvcNAQELBQADggEB
AImYe9wYtILNzDm9+OfEWSCYg02ShmfzsyN0b9E+w0DJTNuK3sS9NUv6W0Em8mvt
b4zHFrgHCk/DeQaBzotPDEQ/xeRNF2xEwF2D/cipQrHMTXly8z7wgVEr+IpDWYKB
EP6gxgYX08gNKZEQwPAjy6bMTSfIUUlo2NL1Bgqlvw6dCXkZeWqwcnsbs67eT4hf
oT1RkKRdyaz9V1zVnpfcPRMRjaxX5TQ8h+P7kOf+S3OyH34azzYphA1wNeZqG8Q9
VF6Cb0a0yl44nq7dm3A7jKx6/thmLFUAb0dLn3dkkU4b3RbwGrRLXn6IegiNPvrb
Ou21ZW2gC7jPt72WMXROC60=
-----END CERTIFICATE-----
PEM
cat > "$TMP/tls.key" <<'PEM'
-----BEGIN PRIVATE KEY-----
MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQC40iCYM08pDj5N
0mmtXxQMEBdXr0UEIKeFbwWWexmd1VeelGkJGKUuBDIGXUBBqYy8qV6MH1uaGiGp
pA0ApzvPmk8UCYGVE7dEuajgBnoSvUvEFLt9rO2mgBgrwVBJYAVQ4LevX/uywT5Z
K761l3QBPZq80VXZgML3Qh04dItsf9OCiSG1ARpVBNMLos4Un/8K9r1M/y0ZYUSH
n5TDRuFrwJ5zE92dBn7jCcCx5QUeFUJFy17DMCpXjRy/eSnWdy/UjcZABympxeu2
8O0G/zU2JDpOIzyjXzHvRStwJH6l51x6qWwaR1nWih54Pr/H2zrFwmSSi8ngBCW8
npcoYi7NAgMBAAECggEBAJ6IJ0tGX7VwsUKhpOIAtzptpwggoEudEvTiuWFNsDhx
Yln1JW+XA0DIenx5CoAIRl8hzKbW0wUJOyy/OiQATs6Rpxkh2lQceExsEI4xIA7o
7o9/1R9E8QirwY/unsaBpa2tRAIbi9PV7HwiiNBM3EWgKRWjXkdWKmZbAKOHXHyw
Zn6LFmPenedB1+z31jhtc6JPJcH/x8ni3qy1t6xbeUv5OvvT8YcNEBumVAL0ocF9
3rYK/VYZNr2BbZ+wMyWYsyFJ370apmxvKilllwEs2qsd2dqRsvVVRx5hDmjWxXWt
8q5XuoOxBt1FTZDv7qA8GCpKQS84k3O+tMqz0bxcfwECgYEA6fegcFikfdD5by6K
xwwFi+OOGe1NBmeWmRj64hA6bQYrisfg3hpMGrWXK3F9Wa5AscXwQucSAu6XzYF0
N+kOMzxDNVD6G4ITnb8ja3dDsEUaEDDCCXe0jHfleDYDCMzOH07RjWegOAj9JSkZ
Vgu8ZATrRXM9bxiB+I+g5o0nTMECgYEAyjmzSyb50Ik8tV76XeTztPR5T1NWrnxM
TLie0lur481uwW3FeV6j02eFpbn5YQZag2TBuTGURAq7V39/Kh+9siR62fvVB79N
woYNCCQEyKwp2dqoRoP9QLrk9WaitYPCpzVi7gicU9qepyxR4mCPZHFmPs502JXM
Av2eOTlQiQ0CgYBftyFYtLreie5xcK3vjlh6iSZqLu1y8E/o5BJHB3KPhZWsmebB
liqKRr3IVQ598M6gq6SGCjgRIQDTXuFnuh1IEqBAIJehR061GyvnXAxCAZMPCpNn
AiTHzoj+68HECN1Oa5VI7xrZsbu2RyEJVZXFqUmCyQlZ+MG7KS8fAqIQQQKBgFzI
bofboSDZ5p28rxindF2hEYugzBOQeh11U4FmiA4j8l4TNFiEYJwdUkeAdXfbx2mj
r/J9We6CEgSKPdkg6RM0A53CGrLMRiwq/w2uIPfFbgpDdZOs+WRam7QwXBT2GDhJ
mVNnZfpfQw2mmwdHkGLgWK4WYawBxrHUlWTh9B59AoGAX2g4j8ZTTbmEI4Fxn8ZZ
i7ssBtVdjPTI2iTUKrGJnbuZnksQR4PZEsXD7ce1kcB7MLtJGcr2kRZDbjbc4+ai
If7TwqcsOgyTIb6+o5cztLsQ4fKkAOZouUV1+ruc7OAPfBaCLVh9vLUg2F2HNEwD
QYXtaT+ICZVJGFvmrhhZu1k=
-----END PRIVATE KEY-----
PEM
kubectl -n $NS create secret tls portal-tls --cert="$TMP/tls.crt" --key="$TMP/tls.key"
rm -rf "$TMP"

kubectl -n $NS create deployment portal --image=nginx:1.27 --port=80
kubectl -n $NS expose deployment portal --name=portal-web --port=80 --target-port=80
kubectl -n $NS expose deployment portal --name=portal-health --port=8080 --target-port=80
kubectl -n $NS expose deployment portal --name=portal-default --port=80 --target-port=80
