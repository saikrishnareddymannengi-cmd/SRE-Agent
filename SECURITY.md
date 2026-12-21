# Security

This repository is a development and evaluation project. Do not connect it to a production or employer-owned system without permission, a reviewed deployment configuration, least-privilege credentials, and appropriate isolation.

## Reporting

Use GitHub's private vulnerability reporting feature if enabled under the Security tab. Otherwise, contact the maintainer privately to request a secure reporting channel. Do not include secrets, internal data, or exploit details in a public GitHub issue.

## Safe local development

- Use a disposable Redis instance and newly created development credentials.
- Never commit .env files, private keys, diagnostic packages, or operational credentials.
- Copy .env.example locally, then fill in secrets. Inject production credentials through an approved secret manager.
- Keep services on localhost; review published Docker ports, TLS, authentication and CORS before any external exposure.
- Review the Docker Compose stack before running it: it contains development credentials, Docker socket and host access mounts, and optional Redis Enterprise services. Do not use it as a hardened production deployment.
- Treat logs, runbooks, and diagnostic output as untrusted input. Require human approval before any write or infrastructure-changing action.

Removing sensitive content from the latest source does not erase older Git objects, cached copies, clones or container layers. Revoke exposed credentials, review provider audit logs, and arrange appropriate history and artifact cleanup. Rotating an encryption master key may require migrating existing ciphertext.

## Scope

The offline snapshot tool requires no credentials and never makes a network connection. Its output contains only a small allowlist of numeric indicators and status fields. The remaining agent integrations require independent testing and security review.
