# Contributing

Thank you for helping improve Redis and platform operations tooling.

Start by describing the operational problem, expected outcome, and a reproducible example. Use synthetic or fully sanitized data; do not share employer information or production credentials.

## Local checks (no credentials needed)

From the repository root, with Python 3.12 installed:

```sh
python -m unittest discover -s tests/offline -v
python scripts/redis_snapshot_triage.py examples/redis-info-demo.txt
```

For the main agent, see the README and local-development guide. Integration tests require a deliberately isolated test environment; do not point them at real systems.

## Pull requests

- Keep one focused change per pull request.
- Include a test or reproducible example and explain any new permissions or dependencies.
- Preserve existing attribution and identify third-party code and its applicable terms.
- Avoid production commands, secret values and unreviewed destructive actions.
- Include actual test results, and clearly note tests not run.

Good first contributions include sanitized sample snapshots, additional deterministic diagnostics, test coverage for incomplete data, and documentation corrections. For security concerns, follow SECURITY.md rather than a public issue.
