# CI utilities

Repository-level checks live here rather than inside the dbt project. The planned Python relation scanner will inspect dbt SQL for hard-coded physical relations and require `source()` or `ref()` for dependencies. It must ignore comments, string literals, and CTE names, report actionable file/line details, and be covered by unit tests.