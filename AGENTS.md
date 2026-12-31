# Anakim

Start with the [plan](docs/plan.md) and [audited releases](docs/dataset.md). Resolve ambiguity before coding. Wait for the user's decision on critical plan changes.

Keep the predictor simple. Test scaling on validation before adding capacity. Report frozen predictions first. Keep joint control, deployment and engineering screens separate. Check measurements against logs and waveforms before accepting simulation changes.

Write conclusions first. Maintain the plan and [changelog](docs/CHANGELOG.md). Audit and reorganize [dataset.md](docs/dataset.md) for every dataset change, including the evidence.

Before finishing, run the [study checks](tests/test_study_contract.py) and `python3 scripts/check_project.py --base HEAD --inventory`. Review each claim in the listed docs, rules and skills. Remove code restatements, enforce testable rules in code before deleting their prose, and keep judgment calls concise. Commit and push to `main`.
