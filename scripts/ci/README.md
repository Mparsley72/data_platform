# CI checks

Repository checks that run without warehouse credentials.

| Script | Enforces |
|---|---|
| `check_sql_relations.py` | Models, snapshots, and tests use `ref()` or `source()`, never a literal relation (ADR-003). |
| `check_model_conventions.py` | Prefixes match the layer, and each model has its own properties file (ADR-003). |
| `check_yaml.py` | Every YAML file parses. |

Run them the way CI does, from the repository root:

```bash
pip install -r scripts/ci/requirements.txt
python -m unittest discover -s scripts/ci -p "test_*.py"
python scripts/ci/check_model_conventions.py analytics/models
python scripts/ci/check_sql_relations.py analytics/models analytics/snapshots analytics/tests
sqlfluff lint analytics/models analytics/tests
```
