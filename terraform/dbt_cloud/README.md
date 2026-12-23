# dbt Cloud

| Job | Environment | Trigger | Runs |
|---|---|---|---|
| UAT pull request | UAT | Pull request into `stage` | Modified models, empty, in an isolated schema, then their unit tests |
| Test stage build | Test | Merge to `stage` | Everything, with data tests |
| Production deploy | Production | Merge to `main` | Modified models and their children |
| Production RNA daily | Production | Daily at 11:00 UTC | RNA freshness, then the `rna_daily` selector |
| Production Dynamic Table checks | Production | Every four hours | Salesforce freshness, then data tests on Dynamic Tables |

Jobs are defined in [`config/jobs.yml`](config/jobs.yml) and environments in [`config/environments.yml`](config/environments.yml). To add a job, copy an entry and edit it. A plan fails if a job has an unknown key, a schedule without a cron, or `--empty` outside UAT.

ADR-008 explains why pull requests build without data. ADR-010 explains why RNA is a daily batch and Salesforce is not.
