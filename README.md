# Secure Remote Access with OpenVPN and TOTP Two-Factor Authentication

A self-hosted VPN gateway on Ubuntu 24.04 where every user needs **a client certificate and a password plus a one-time code** to connect. I designed, built and tested it as my M.Tech major project in Information and Cyber Security.

![Architecture](docs/architecture.png)

## What it does

- Encrypts remote access with **TLS 1.3** and **AES-256-GCM**
- Checks identity twice: an **X.509 client certificate** (Easy-RSA PKI) and **password + Google Authenticator TOTP** through Linux **PAM**
- Limits exposure with an **nftables** firewall: only UDP 1194 is open, and VPN traffic is NATed out
- Lets you revoke a lost device's certificate without rebuilding the PKI
- Works with Android, Linux and Windows OpenVPN clients

## How a login works

1. The client presents its certificate, and the server checks it against the CA (and the CRL).
2. A TLS 1.3 handshake sets up the session keys and the AES-256-GCM data channel.
3. The user enters their password followed by the current 6-digit TOTP code.
4. The OpenVPN PAM plugin passes both to the `openvpn` PAM service, which checks the Unix password and the TOTP.
5. On success the client gets an address from `10.8.0.0/24`. On failure the connection is dropped and logged.

## Repository layout

| Path | What it is |
|---|---|
| `configs/server.conf` | OpenVPN server configuration (sanitized excerpt) |
| `configs/pam-openvpn` | PAM service that requires password and TOTP |
| `configs/nftables.example` | Example firewall and NAT policy |
| `scripts/generate-pki.sh` | Easy-RSA commands: CA, server and client certificates, CRL, tls-crypt key |
| `scripts/enroll-totp.sh` | Per-user TOTP enrollment |
| `docs/architecture.png` | Architecture diagram |

## Setup outline

```bash
sudo apt update
sudo apt install openvpn easy-rsa libpam-google-authenticator nftables
./scripts/generate-pki.sh client1         # inside your easy-rsa directory
./scripts/enroll-totp.sh                  # each VPN user, once
sudo cp configs/pam-openvpn /etc/pam.d/openvpn
sudo cp configs/server.conf /etc/openvpn/server/server.conf
sudo nft -f configs/nftables.example
sudo systemctl enable --now openvpn-server@server
```

Create each client's `.ovpn` profile with the CA certificate, the client certificate and key embedded, plus the server address. Do not publish those files.

## Test results (lab environment)

| Check | Result |
|---|---|
| Dual-factor login | Worked on Android, Linux and Windows |
| Throughput | About 400–700 Mbps |
| Added latency | About 5–15 ms |
| Handshake with TOTP entry | About 2.5–4.8 s |
| Expired or reused TOTP | Rejected |
| Missing or invalid certificate | Handshake fails |
| Wrong password | Rejected by PAM |
| Captured traffic | Ciphertext consistent with AES-256-GCM |
| DNS leak check | Queries left through the tunnel resolvers |

These numbers come from one lab testbed and depend on hardware and network path.

## Limits and next steps

- Single server, with no high availability
- TOTP secrets live on the gateway, so they need strict file permissions and backups
- No large-scale concurrent-user or independent penetration testing yet
- Possible next steps: LDAP/central directory integration, a second gateway, centralized log monitoring

## Security notes

- This repository holds **no keys, certificates, TOTP secrets or client profiles**. Never commit those.
- The example PKI script uses `nopass`. Protect the CA key with a passphrase and keep it offline in production.
- Review `server.conf` and the firewall rules for your own network before use.

## Skills shown

OpenVPN, PKI and certificates (Easy-RSA), TLS 1.3, PAM, TOTP, nftables, Ubuntu Linux administration, shell scripting, network security.
