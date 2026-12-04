# Security Policy

## Supported versions

While the project is pre-1.0, only the latest released minor version receives fixes.

| Version        | Supported |
|----------------|-----------|
| latest `0.x`   | yes       |
| older          | no        |

## Reporting a vulnerability

**Do not open a public issue.**

Report privately through GitHub: **Security → Report a vulnerability**
(https://github.com/cassiossantos/rust-test/security/advisories/new).

Please include the affected version, platform, steps to reproduce and impact.
We aim to acknowledge reports within 5 business days and will keep you updated
until a fix is released. Reporters are credited in the advisory unless they
prefer otherwise.

## Verifying releases

Every release ships `SHA256SUMS` and a SLSA build provenance attestation:

```shell
gh attestation verify <archive> --repo cassiossantos/rust-test
```
