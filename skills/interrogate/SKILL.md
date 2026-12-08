---
name: interrogate
description: Stress-test a diff or change adversarially to find flaws, keeping only proven issues.
---

# Adversarial Diff Interrogation

1. Inspect the diff critically for edge cases, regressions, race conditions, security/validation gaps, and broken assumptions.
2. Verify each candidate issue against code paths, types, tests, or live execution.
3. Keep **only proven flaws** with concrete evidence; drop speculative or unconfirmed complaints.
