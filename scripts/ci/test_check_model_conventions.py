import tempfile
import unittest
from pathlib import Path

from check_model_conventions import check_tree


class ModelConventionTests(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self._tmp.cleanup)
        self.root = Path(self._tmp.name)

    def add_model(self, path: str, properties: str | None = "default"):
        sql_path = self.root / f"{path}.sql"
        sql_path.parent.mkdir(parents=True, exist_ok=True)
        sql_path.write_text("select 1 as id", encoding="utf-8")
        if properties == "default":
            properties = f"models:\n  - name: {sql_path.stem}\n    description: A model.\n"
        if properties is not None:
            sql_path.with_suffix(".yml").write_text(properties, encoding="utf-8")

    def problems(self) -> list[str]:
        return [problem for _, problem in check_tree(self.root)]

    def test_accepts_conforming_models(self):
        self.add_model("staging/rna/stg_rna__loan")
        self.add_model("intermediate/party/map_account_customers")
        self.add_model("curated/dimensions/dim_customers")
        self.add_model("marts/deposits/semantic_deposits_daily_balances")
        self.add_model("integrations/salesforce/salesforce__account_customer_status")
        self.assertEqual(self.problems(), [])

    def test_flags_prefix_in_wrong_layer(self):
        self.add_model("curated/facts/dim_customers")
        self.assertIn("must start with fct_", self.problems()[0])

    def test_flags_staging_model_named_for_another_source(self):
        self.add_model("staging/rna/stg_salesforce__account")
        self.assertIn("must start with stg_rna__", self.problems()[0])

    def test_flags_unrecognized_curated_directory(self):
        self.add_model("curated/reports/fct_things")
        self.assertIn("not a recognized model directory", self.problems()[0])

    def test_flags_missing_properties_file(self):
        self.add_model("curated/facts/fct_things", properties=None)
        self.assertEqual(self.problems(), ["missing properties file fct_things.yml"])

    def test_flags_shared_properties_file(self):
        shared = "models:\n  - {name: fct_things, description: x}\n  - {name: fct_other, description: y}\n"
        self.add_model("curated/facts/fct_things", properties=shared)
        self.assertIn("must describe only fct_things", self.problems()[0])

    def test_flags_missing_description(self):
        self.add_model("curated/facts/fct_things", properties="models:\n  - name: fct_things\n")
        self.assertIn("no model description", self.problems()[0])


if __name__ == "__main__":
    unittest.main()
