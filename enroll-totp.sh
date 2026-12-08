#!/usr/bin/env bash
# Run once as each VPN user. Scan the QR code with Google Authenticator.
# -t time-based, -d disallow reuse, -f force write, -r 3 -R 30 rate limit, -W minimal window
google-authenticator -t -d -f -r 3 -R 30 -W
