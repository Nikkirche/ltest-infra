# Farm repository eligibility

Keep only repositories whose pinned product sources contain concurrency code,
or repositories required by a retained consumer. Record implementation evidence
or a concrete dependency path in `docs/concurrency-policy.md` when changing the
catalog.

Qualifying product code includes workers/tasks, synchronization, atomic shared
state management and deliberate thread-local state isolation. Examples, tests,
vendored engines, benchmark barriers and formatting/serialization adapters for
atomic values alone do not qualify a project. A general-purpose library with
real internal concurrency can qualify; identify functional-only test selections
separately from threaded coverage. Prefer bounded original concurrent tests.

Follow the user's requested popularity cutoff. Preserve upstream bodies,
assertions and loop/worker counts, native framework engines and required helper
dependencies. Validate catalog/dependency changes in Docker and preserve retained
execution settings. Keep raw results under the ignored results/ directory.

Respect current session staging instructions and preserve unrelated staged work.
Do not commit without the user's explicit approval.

## Integration layout

Keep each archive's source overlay and build/test registrations under
`projects/<archive>/`; shared LTest rules belong in `rules/`. Follow
`projects/README.md` for source-of-truth files and regeneration. Preserve root
target labels and execution settings when reorganizing integrations; use
`concurrency/compare_graphs.py` on Docker Bazel query XML snapshots to check them.
