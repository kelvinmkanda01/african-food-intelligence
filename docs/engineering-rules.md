# Engineering rules

These rules govern design, implementation, review and maintenance.

## Rules for building software
1. Make the main path easy to follow.
2. Tame complexity by wrapping it behind small, clear interfaces.
3. Keep external systems behind a boundary.
4. Make invalid states harder to represent.
5. Separate decisions from actions.
6. Make errors useful.
7. Keep changes focused.
8. Make the next change easier.

## Simplification principles
1. Visible logic.
2. Meaningful names.
3. Contained dependencies.
4. Safer states.
5. Separated decisions.
6. Understandable failures.
7. Focused changes.
8. Other developers should be able to understand, change and trust the system.

## Required workflow
For each change: define the problem and acceptance criteria; identify boundaries; implement the smallest coherent change; add tests; test normal, invalid and failure paths; review security and data integrity; document operational impact.

## Data integrity
- Never invent observations or silently fill missing values.
- Preserve original source values and units.
- Distinguish observed, estimated, imputed and forecast data.
- Flag outliers; do not automatically delete them.
- Make ingestion idempotent.
- Do not publish invalid batches as successful.
- Retain source, retrieval time, source record identifier and transformation version.
