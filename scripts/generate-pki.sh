#!/usr/bin/env bash
# Example: build the PKI with Easy-RSA 3 (run inside your easy-rsa directory).
# Keys are created with "nopass" for unattended server start. In production,
# protect the CA key with a passphrase and keep it offline.
set -euo pipefail
./easyrsa init-pki
./easyrsa build-ca nopass
./easyrsa build-server-full server nopass
./easyrsa build-client-full "${1:-client1}" nopass
./easyrsa gen-crl
openvpn --genkey secret ta.key
