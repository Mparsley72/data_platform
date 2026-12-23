import unittest

from check_sql_relations import find_hard_coded_relations


class RelationScannerTests(unittest.TestCase):
    def test_flags_fully_qualified_from_and_join(self):
        sql = "select * from analytics_prod.curated.dim_customers c join RAW_DB.CRM.ACCOUNT a on 1=1"
        found = find_hard_coded_relations(sql)
        self.assertEqual(len(found), 2)
        self.assertEqual(found[0][1], "analytics_prod.curated.dim_customers")
        self.assertEqual(found[1][1], "RAW_DB.CRM.ACCOUNT")

    def test_flags_unqualified_literal_relation(self):
        found = find_hard_coded_relations("select * from hard_coded_customer_table")
        self.assertEqual(found, [(1, "hard_coded_customer_table")])

    def test_ignores_comments_and_string_literals(self):
        sql = """
        -- from analytics_prod.curated.fake
        select 'join raw_db.crm.fake' as note
        from analytics_prod.curated.real
        /* join raw_db.crm.hidden */
        """
        found = find_hard_coded_relations(sql)
        self.assertEqual([item[1] for item in found], ["analytics_prod.curated.real"])

    def test_ignores_cte_reference(self):
        sql = "with customer_rows as (select 1 as id) select * from customer_rows"
        self.assertEqual(find_hard_coded_relations(sql), [])

    def test_ignores_subqueries_and_table_functions(self):
        sql = "select * from (select 1) q, table(generator(rowcount => 2))"
        self.assertEqual(find_hard_coded_relations(sql), [])

    def test_does_not_flag_jinja_refs(self):
        sql = "select * from {{ ref('dim_customers') }} join {{ source('crm', 'account') }} using (id)"
        self.assertEqual(find_hard_coded_relations(sql), [])

    def test_ignores_prose_and_apostrophes_in_jinja_comments(self):
        sql = "{#- Rebuilds from the account's first day. -#}\nselect * from {{ ref('dim_dates') }}"
        self.assertEqual(find_hard_coded_relations(sql), [])

    def test_recognizes_ctes_that_follow_jinja_blocks(self):
        sql = """
        with a as (select 1 as id),
        {% if is_incremental() %}
        b as (select * from a),
        {% endif %}
        {# note #}
        c as (select * from a)
        select * from c join b using (id)
        """
        self.assertEqual(find_hard_coded_relations(sql), [])

    def test_reports_the_right_line_inside_a_jinja_block(self):
        sql = "select 1\n{% if is_incremental() %}\nunion all select id from raw.crm.lead\n{% endif %}"
        self.assertEqual(find_hard_coded_relations(sql), [(3, "raw.crm.lead")])


if __name__ == "__main__":
    unittest.main()
