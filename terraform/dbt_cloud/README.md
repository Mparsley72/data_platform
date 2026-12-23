# dbt Cloud

| Job | Trigger | Runs |
|---|---|---|
| Pull request CI | Pull request into `stage` | Modified models, empty, in an isolated schema, then their unit tests |
| Stage build | Merge to `stage` | Everything, with data tests |
| Production deploy | Merge to `main` | Modified models and their children |
| Production hourly | Hourly at :10 | Freshness check, then the `scheduled_build` selector |

ADR-008 explains why pull requests build without data and why the hourly job leaves out Dynamic Tables.
