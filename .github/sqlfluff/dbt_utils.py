"""Lint-time stand-in for the dbt_utils package.

SQLFluff's Jinja templater cannot load dbt packages or query a relation, so
star() renders as a plain wildcard while linting.
"""


def star(*args, **kwargs):
    return "*"
