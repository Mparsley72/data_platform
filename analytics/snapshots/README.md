# Snapshots

SCD Type 2 history for sources that keep only current state.

| Snapshot | Strategy | Reason |
|---|---|---|
| `snap_rna__loan` | `timestamp` on `updated_at` | Servicing updates the timestamp on every change, so versions line up with source time. |
| `snap_rna__person`, `snap_rna__org` | `check` on selected columns | Only listed attributes are worth a new version. |

- Snapshots see the state at each run. A value that changes twice between runs leaves one version.
- `hard_deletes='invalidate'` closes the open version when a key disappears from the source.
- Sync metadata is left out so a routine sync never creates a version.
- Snapshots cannot be rebuilt. Never drop the `DBT_DEFAULT` schema in production.
