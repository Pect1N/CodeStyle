# Python project style

**Status:** proposed v0.4.2, December 2026. **Supersedes:** v0.1.1; version aligned with Code Style.

**Companion:** [Code Style v0.4.2](codestyle_rustam_v0.4.2_en.md). **Scope:** department Python libraries, applications, ML, data generation, numerical models, DSP and hardware-oriented research.

> **MUST / MUST NOT** — mandatory; violations block acceptance unless an exception is approved. **SHOULD / SHOULD NOT** — default practice; justify deviations proportionately. **MAY** — optional.

## 0. Scope and responsibility

Another engineer should be able to obtain, understand, reproduce, test, modify and deliver the project without the author's workstation or undocumented commands.

| Area | Source of truth |
|---|---|
| Python names, formatting, interfaces, types, comments, test implementation | Code Style |
| Numerical/ML/DSP semantics within functions/classes | Code Style |
| Layout, package names, dependencies, platforms | Project Style |
| Tool versions, automation, CI, test scope/coverage | Project Style |
| Evaluation protocols, datasets, artifacts, benchmarks | Project Style |
| Configuration schemas, CLI, deployment, releases | Project Style |
| Agent workflows and task-specific instructions | Project `AGENTS.md` or equivalent |
| Data classification, security approvals, legal duties | Organizational policy |

Each standard takes precedence in its own scope; security, confidentiality, law and external requirements take precedence over both. Record deviations (§16); the body overrides informative configuration examples. Neither standard overrides contractual acceptance criteria or authorizes external services.

## 1. Project profiles and ownership

Use Code Style §0.1 profiles. A repository may combine profiles; prototypes/notebooks do not weaken maintained packages or reusable scripts. Shared research is the default for shared departmental R&D.

| Requirement | Production | Shared research | Exploration |
|---|---|---|---|
| Owner, purpose, entry point | MUST | MUST | SHOULD |
| Reproducible environment | MUST | MUST | SHOULD |
| Maintained-code source gates | MUST | MUST | SHOULD |
| Appropriate automated tests | MUST | MUST | MAY |
| Repeatable runs and provenance | MUST where relevant | MUST | SHOULD |
| Controlled evaluation protocol | MUST where relevant | MUST where relevant | SHOULD |
| Versioned deliverables and acceptance evidence | MUST | MUST for delivered/reported results | MAY |
| Security, data restrictions, truthful reports | MUST | MUST | MUST |

Delimit exploration explicitly; isolate it from maintained dependencies and do not use it as the sole reproducible basis of a delivered result. Promote before reuse/publication/delivery: document contracts, lock the environment, add appropriate tests and pass destination gates.

### 1.1. Project declaration (MUST for maintained projects)

README or `PROJECT.md` identifies:

- Purpose, users, scope/non-goals, maintainer/team and review/approval roles.
- Profiles, exploration paths, pinned standards versions, supported Python/OS/CPU/hardware/accelerator/deployment targets.
- Canonical repository, dependency workflow, check/run commands, approved data/artifact locations and confidentiality restrictions.
- Deviations, acceptance criteria and applicable external requirements.

Small projects may use README alone. Avoid arbitrary document counts; designate one source of truth for code/configuration.

## 2. Repository and package layout

### 2.1. Recommended structure (SHOULD)

Scale layout to project size; optional paths may be absent. Example for a maintained package with experiments:

```text
project-name/
├── README.md
├── pyproject.toml
├── uv.lock                     # if using uv
├── .python-version             # if managed by a runtime selector
├── .gitignore
├── .editorconfig
├── .pre-commit-config.yaml      # optional local hooks
├── Makefile                    # optional command aliases
├── AGENTS.md                   # only if agents are used
├── LICENSE                     # or internal-use notice, as authorized
├── src/
│   └── project_name/
│       ├── __init__.py
│       ├── cli.py
│       └── ...                 # cohesive domain modules
├── tests/
│   ├── unit/
│   ├── integration/
│   └── fixtures/              # small approved deterministic fixtures
├── configs/                   # versioned run configuration
├── research/                  # maintained experimental code by default
│   └── notebooks/             # explicitly delimited exploration/reporting
├── scripts/                   # thin orchestration and utilities
├── docs/                      # design, protocol, results, decisions
└── .gitignore-controlled local directories:
    data/, runs/, artifacts/, build/, dist/, .venv/
```

The last line lists local paths, not a literal directory. Use approved external storage for large datasets/results; small projects may be flatter. Prefer `src/` layout for reusable distributable packages unless justified otherwise.

### 2.2. Naming and boundaries

- Use stable descriptive lowercase-hyphen repository/distribution names and `snake_case` import packages; record differing names. Avoid unrelated global names and module versions in lieu of version control.
- Keep reusable algorithms in importable modules; scripts orchestrate rather than duplicate, notebooks are not library dependencies. Organize by domain responsibility, not arbitrary size; define subsystem interfaces, avoid cycles and catch-all utilities.
- Separate model/data/training/inference/evaluation/orchestration as needed; for DSP/hardware distinguish reference arithmetic, design/config, simulation, verification and I/O. Avoid empty directories and speculative frameworks. No implicit `sys.path` edits, IDE or working-directory dependency for library imports.

### 2.3. Generated, external and legacy files

Identify generated/vendor files with provenance, generation command and license/approval. Do not edit generated files manually unless required; scope exclusions and check handwritten adapters. Avoid source duplication across experiments; use Git or immutable snapshots.

## 3. Documentation and commands

Maintained projects MUST provide a fresh-checkout quick start: installation, configuration, data prerequisites, checks, minimal safe run, expected outputs/locations and material hardware/memory/driver/permission requirements. Private notes cannot be the only instructions.

Design docs SHOULD explain non-obvious architecture, contracts, trade-offs, evaluation and limitations. Keep them current without duplicating discoverable details. Lightweight ADRs (`docs/decisions/`) MAY record decisions; Markdown is the default unless delivery requires otherwise.

Provide stable commands via Make, another runner or documented direct calls; recommended names:

| Command | Responsibility |
|---|---|
| `make check` | Non-mutating lint, format, typing, default tests |
| `make format` | Explicit local formatting/safe fixes |
| `make test` | Default tests |
| `make test-integration` | Integration suite |
| `make build` | Build distributable artifacts |
| `make smoke` | Small representative end-to-end run |

CI/developers SHOULD use the same commands. No hidden failures (`|| true`), auto-upgrades or silent fallback. Keep expensive training and GPU/hardware validation out of routine lint/unit tests; document separate commands.

## 4. Runtime, platform and hardware support

Declare supported Python version/range and tested platforms (MUST). Recommended starting profile: **Python 3.11 / Linux x86_64**, not a permanent mandate. Document and validate alternatives.

- Choose compatible frameworks, hardware, security and deployment versions; review support/EOL and approve any prolonged unsupported runtime. State OS/architecture, framework build, CUDA/ROCm/runtime/driver constraints as relevant; distinguish compatibility from exact run environment.
- Windows/macOS support is not assumed; document validated workflows and coverage if supported. Use explicit platform branches. GPU/accelerator projects MUST state device capability and CPU fallback; never silently change precision/results/performance.
- Hardware research MUST record target board/device, clock assumptions, numeric format, toolchain/version and simulation/synthesis constraints as relevant, subject to NDA. Pin tools/runtime; upgrades require compatibility and regression checks.

## 5. Environment and dependencies

### 5.1. Dependency source of truth (MUST)

Declare direct runtime/dev dependencies in `pyproject.toml` or approved equivalent. Use isolated environments and committed locks or equivalent reproducible specifications for maintained applications and runs. Libraries may declare compatible ranges with locked dev/test environments.

- `uv` is recommended, not mandatory; conda, pip-tools, Poetry or approved alternatives must provide equivalent reproducibility. Pin resolved Ruff, mypy, test runner and other tools; local checks/hooks/CI use the same versions, never unpinned `latest`.
- Informative snapshot from the previous revision (7 December 2026): [Ruff 0.17.6](https://pypi.org/project/ruff/0.17.6/), [mypy 2.4.1](https://pypi.org/project/mypy/2.4.1/). Not minimum or mandated versions; verify releases, runtime/plugin compatibility and approved availability before pinning/upgrading.
- Locks do not capture all system/hardware properties. Document system libraries, compiler, driver, runtime and accelerator packages. Separate runtime, dev/test and optional dependencies; assess need, maintenance, compatibility, license and data/security risks before adding.
- Use approved sources/mirrors; no credentials in URLs/config. Pin non-registry dependencies to immutable revisions/checksummed artifacts; no silent required editable copies outside repo. Offline work uses approved wheel/cache mirrors or snapshots; ordinary workflows must not require public-network access.

### 5.2. Reference uv workflow

- `uv lock --check`: check lock existence/freshness without provisioning; suitable for lightweight PR gates.
- `uv sync --locked`: provision from a current lock, fail if missing/stale; CI installation gate.
- `uv sync --frozen`: use lock without checking freshness; only documented controlled cases (verified snapshot or staged build followed by `--locked`). MUST NOT replace normal CI freshness verification.

```bash
# From the project root, using the documented uv and Python versions.
uv lock --check
uv sync --locked
uv run --locked ruff check .
uv run --locked ruff format --check .
uv run --locked mypy
uv run --locked pytest -m "not (integration or slow or gpu or hardware)"
```

Declare dev tools, mypy target paths and markers first. Without separate slow/hardware suites, plain `pytest` may suffice. A clean environment may need approved caches/repositories. Use `uv lock` only for intentional dependency changes; review the diff. Configure framework indexes/optional groups explicitly.

## 6. Configuration and execution interfaces

### 6.1. Configuration (MUST)

- Use versioned declarative configuration (TOML/YAML/JSON or approved equivalent) with typed or runtime-validated input schemas. Mathematical constants follow Code Style. Document required fields, defaults, units, ranges, path resolution and schema versions; reject unknown/invalid fields by default when they risk mistakes, allow explicit extensions.
- Define precedence; recommended: built-in defaults < versioned config < documented environment overrides < CLI. Secrets use a separate channel. Save resolved effective configuration per material run, excluding secrets/restricted fields, not just original config.
- No workstation-specific absolute paths in shared config; define relative path base. Machine settings/data roots go in local untracked config/environment or approved infrastructure. Reject incompatible models/checkpoints/devices/precision early; no silent fallback.

### 6.2. CLI (SHOULD / MUST)

Provide documented entry points for actual user operations (`train`, `infer`, `evaluate`, `generate-data`, `simulate`), separate differing contracts, not every helper. Use `argparse`, Typer or approved alternative.

- CLI MUST provide help, required inputs, output paths, defaults and meaningful exit codes (nonzero means failure); diagnostics stderr, documented structured stdout/file output.
- Make destructive/expensive actions explicit; no silent overwrite of finalized runs/inputs, use explicit overwrite/resume where relevant. No prompts in unattended jobs unless explicitly interactive. Distributable packages must run after installation outside checkout; no IDE-specific launch requirement.

## 7. Version control and collaboration

### 7.1. Repository hygiene (MUST)

Version maintained code, configs, schemas, tests, docs and relevant locks; Git is recommended. Keep secrets, environments, caches, data, large checkpoints and generated outputs outside ordinary Git unless authorized; small approved fixtures/references may be versioned. Maintain `.gitignore` and compatible output paths; ignore is not a security boundary.

- Keep main delivery branch valid; choose simple reviewable branches/changesets under team policy, not mandatory GitFlow/trunk/release branching. Cohesive commits, meaningful messages; separate functional, formatting and experimental changes; coordinate shared-history rewrites.
- Review dependency/lock and binary changes; record significant external/generated inputs and provenance. Protect release tags/canonical artifacts from unnoticed modification; integrate reviewed compute-node fixes into canonical source.

### 7.2. Review and integration

Maintained changes MUST receive appropriate human review before integration under project policy: Code Style §17, tests, correctness, data/metrics, compatibility, resources and security. Explicitly record small-team/sole-maintainer exceptions; do not imply independent review when absent.

PR/MR or equivalent SHOULD state purpose, scope, changed behavior, validation, limitations and remaining work. Mark unrun checks and unavailable hardware; never report skipped/unrun tests as passed.

## 8. Quality gates, testing and CI

### 8.1. Canonical gates (MUST)

Maintained Python uses pinned Ruff lint, format check, strict mypy and applicable default tests in CI or approved reproducible equivalent. Checks are non-mutating and fail on violations; local hooks are not CI evidence. If CI is unavailable due to infrastructure/confidentiality, document offline/local gates and evidence.

Enumerate targets/exclusions including maintained `research/`, tests and scripts. Match profiles; excluded notebooks/vendor/generated paths must not bypass maintained checks. Missing GPU/service does not waive required gates: schedule separately and require target validation before hardware-dependent delivery.

### 8.2. Test strategy

| Category | Scope |
|---|---|
| Unit | Isolated deterministic contracts/boundaries |
| Integration | Modules, CLI, serialization, model/data pipeline |
| Regression | Fixed defects and protected behavior |
| Numerical/reference | Independent analytical/reference comparison |
| End-to-end/smoke | Representative delivered pipeline |
| Hardware/performance | Target correctness and measured constraints |

Production/shared research MUST test according to risks and claims; not every category is required. Maintained computational code needs correctness tests; delivered pipelines need representative integration or end-to-end checks. Numerical claims require independent references or justified invariants/tolerances. CPU smoke tests do not establish GPU/FPGA equivalence.

- Default tests SHOULD be quick, isolated and runnable on baseline without private datasets or public internet; use small approved fixtures, deterministic synthetic inputs or approved mocks.
- Declare slow/integration/GPU/hardware markers. Missing prerequisites may explicitly skip nonrequired tests; a required delivery gate must fail or report incomplete validation. Keep small versioned golden outputs attributable to independent references; explain updates, never hide regressions.
- Track xfails/skips with reasons and review dates where appropriate. Maintained pytest SHOULD enable strict xfail; unexpected passes fail until reviewed. Report pass/fail/skip/xfail/xpass and unrun suites.
- Production SHOULD treat unexpected warnings as errors; shared research SHOULD surface/review warnings, particularly numerical, deprecation and resource warnings. Use targeted documented category/message/module filters for unavoidable third-party warnings; test intentional warnings, avoid indiscriminate suppression.
- Coverage diagnoses gaps, not correctness. Where measurement is reliable, maintained code SHOULD avoid regression: compare like-for-like coverage for affected files, cover new/changed behavior, justify decreases (e.g. removing tested dead code). Changed-line and file coverage differ. Risk-based thresholds only; no arbitrary department-wide percentage.

### 8.3. CI and clean-environment checks

Use approved CI/internal runner, locked environment and canonical commands matching local development. Cover declared platform/runtime combinations; distinguish merge, scheduled and release gates rather than running expensive experiments per commit.

Before release, build distributable artifact and install/test in a clean environment outside source tree; verify package data, entry points and imports without checkout. Expose failures, retain approved logs/results; cache by lock/runtime/platform compatibility, never as sole environment copy.

## 9. Research, datasets and evaluation

### 9.1. Input provenance (MUST where relevant)

Identify material datasets/inputs by name, version and stable manifest/hash or immutable ID. Record source, authorization/license, collection/generation, preprocessing, annotation and limitations. Synthetic data: generator revision, parameters, seeds and source assets/versions. Hardware/simulation: waveform, stimulus, numeric representation and relevant target configuration.

Use approved storage for large/restricted data; never commit confidential samples, personal data or third-party assets without permission. Prefer small sanitized fixtures; document retrieval/access without secrets or prohibited disclosures.

### 9.2. Evaluation protocol and leakage (MUST where relevant)

Before comparisons define task, acceptance metrics, evaluator version/config, baseline and split protocol. Record train/validation/test IDs or manifests, grouping and seeds; use group-aware splits for correlated samples (document/source/session/subject). Fit preprocessing and tune only on permitted data.

- Select models/thresholds on train/validation; final test remains independent. Never optimize on it and report it untouched. Disclose test-influenced decisions and establish new held-out evaluation where feasible.
- Compare under identical conditions or disclose differences. Record denominators, matching, aggregation, ignored cases and uncertainty/repetition policy. No silent metric, split or pre/postprocessing changes across variants.
- Record primary and relevant secondary metrics. Do not cherry-pick or present best seed as typical. Use multiple seeds/uncertainty estimates for material stochastic variability; justify repetitions by cost and scientific purpose.
- Separate exploratory from confirmatory analysis. Preserve relevant negative results and failed hypotheses; report unmet criteria, missing baselines and limitations rather than redefining goals.

### 9.3. Run metadata and reproducibility

Material shared research runs/reported results MUST be traceable. Record at least applicable fields:

| Field | Content |
|---|---|
| Identity | Run ID, timestamp/time zone, status |
| Source | Commit, dirty changes or immutable snapshot ID/hash |
| Environment | Lock hash, Python/tool/framework versions, OS, hardware/driver/runtime |
| Configuration | Effective validated config, command, overrides |
| Inputs | Dataset/split/fixture IDs and checksums, initial weights/reference model |
| Randomness | Seeds/PRNG policy, deterministic flags, workers/distributed settings |
| Precision | dtype, accumulation, mixed precision, device/backend flags |
| Evaluation | Metric/evaluator version, protocol, outputs, baseline |
| Results | Artifact locations/checksums, logs, metrics, errors, limitations |

Use machine-readable manifests or equivalent approved trackers; no mandated vendor. Record failed/interrupted status. Distinguish bit-exact replay, tolerance-based numerical reproducibility and statistical repeatability; state the claim and justification, not assumed bitwise equality across hardware/frameworks.

Separate experiment manifests (planned seeds/configurations/protocol/run IDs) from run manifests (actual seed or named RNG keys/seeds, effective config/status). Planned lists do not establish execution; include failures/missing runs in aggregate interpretation.

A clean checkout, manifest, approved inputs and environment instructions should permit reruns. Preserve final code/config/evaluator/input identity even after scratch runs are removed.

### 9.4. Notebooks and exploration

Notebooks MAY support exploration/reporting in documented paths, not reusable package modules. Apply confidentiality, remove restricted outputs before sharing, avoid hidden cell state for reported results. Ruff/mypy may exclude isolated notebooks; shared notebooks SHOULD receive readability/reproducibility review. Promote reusable logic to tested `.py` modules and document reproduction; maintained `research/` scripts retain normal checks.

## 10. Performance and hardware-oriented validation

For latency, throughput, memory, energy or resource claims, record repeatable benchmark and baseline: input shape/size, batch, warm-up, repetitions, timing, device, framework mode, precision, compilation/caching and whether preprocessing/I/O/transfers are included. Synchronize asynchronous execution for valid timing; report variability/representative statistics and distinguish cold start from steady state.

Compare equivalent work and comparable quality. Disclose precision/input/batch/hardware/stage differences; report absolute values with units and relative gains. Operation counts/resource estimates are not measured energy/latency without explicit model and assumptions.

For DSP/fixed-point/hardware, document reference arithmetic, test vectors, tolerance/bit-exact criterion, sample rate, latency/state and target toolchain. Distinguish analytical estimates, RTL simulation, synthesis/place-and-route estimates and physical measurements; none substitutes for another without justification. Preserve scripts and inputs.

## 11. Artifacts, formats and storage

- Use predictable layout, unique IDs and explicit destinations, e.g. `runs/<run_id>/` with required `manifest.json`, `config.yaml`, `metrics.json`, `logs/`, `checkpoints/`, `predictions/`, `plots/`.
- Prefer documented interoperable formats (JSON/TOML metadata, CSV/Parquet tables, NPZ/domain numeric formats, approved models). Consider precision, scale, tooling and compatibility before mandating formats/dependencies. Version schemas where needed; document fields, units, dtype, shape, coordinates and encoding; validate reads and preserve precision in migrations. Distinguish public artifacts from private state/data.
- Store large data/checkpoints in approved storage with immutable IDs/hashes; retain canonical artifact/provenance, avoid scattered duplicates. Checksums detect corruption, not authenticity.
- Atomically finalize critical outputs where supported; document durability and partial-write recovery. Interrupted output is not complete. Define resume/checkpoint compatibility and state for training/streaming.
- Define retention, backups, access and deletion by policy, reproducibility and capacity. Never delete sole reproducible evidence for delivered results; local copies are caches unless designated otherwise.

Illustrative compact run manifest (not a prescribed schema):

```json
{
  "schema_version": 1,
  "run_id": "example-001",
  "status": "completed",
  "source": {"revision": "<commit-or-snapshot-id>", "dirty": false},
  "environment": {"lock_sha256": "<sha256>", "python": "3.11.x"},
  "config_path": "config.yaml",
  "inputs": {"dataset_id": "example-v1", "split_id": "split-v1"},
  "seed": 2020,
  "evaluation": {"protocol_id": "protocol-v1", "metrics_path": "metrics.json"},
  "artifacts": []
}
```

Extend to all relevant §9.3 fields; this is not a complete real-run record. Multiple RNGs within a run may use named `rng_seeds`. A separate series manifest:

```json
{
  "experiment_id": "example-series-001",
  "protocol_id": "protocol-v1",
  "planned_seeds": [2020, 2021, 2022],
  "runs": [
    {"seed": 2020, "run_id": "example-001"},
    {"seed": 2021, "run_id": "example-002"},
    {"seed": 2022, "run_id": "example-003"}
  ]
}
```

Run manifests establish actual execution/status; a series manifest does not prove all runs succeeded.

## 12. Remote compute and deployment

- Designate canonical repository/targets. Deploy reviewed revisions or immutable snapshots with config and lock/environment identity using Git, approved sync, containers, packages or equivalent; Git is not required on compute nodes.
- Record snapshot/source and target environment in job metadata; verify transfers when integrity matters. Avoid untracked node edits; integrate fixes into canonical source and redeploy.
- Use approved access controls, SSH credentials and scheduling; never disable host verification or embed credentials. No mandatory external telemetry/cloud.
- Make long jobs recoverable where justified: durable logs, exit status, job ID, checkpoint/resume, safe cancellation, owner. Choose tmux, scheduler or service manager per infrastructure.
- Retrieve outputs explicitly and non-destructively; never sync artifacts over source. Verify completeness, record failures and authoritative machine for each artifact.
- Production deployment documents installation, runtime, config, smoke/health checks and rollback/recovery; validate actual target. Container/build success alone is not deployment correctness.

## 13. Security, confidentiality and licensing

Follow organizational network/export/NDA/data-classification/software policy. This standard does not authorize public uploads of code, data, weights, hardware details or logs.

- Classify inputs/outputs/fixtures/diagnostics; restrict access and use approved storage. Avoid sensitive details across boundaries; use sanitized examples.
- Use approved secret storage/injection and least privilege; no credentials in Git, lock URLs, configs, logs or manifests. Exposure requires incident reporting/revocation, not merely deleting a commit.
- Review dependency provenance, licenses and security issues; retain vendor/data/model notices as required. Public download does not imply permission. Define trust policy for executable models/checkpoints/scripts; verify provenance/integrity and prefer safer formats.
- Only approved integrations, AI, telemetry, package indexes, CI and trackers; restricted projects default to local/offline-compatible workflows. No unauthorized sensitive context sent to services/agents. Record restrictions affecting reproduction without revealing restricted details; provide authorized internal reproduction path where possible.

## 14. Versioning, release and delivery

Choose proportional versioning: SemVer recommended for stable public APIs; dated research releases/versioned bundles are acceptable if identity/compatibility are clear. Keep commit/snapshot ID; avoid `final_final` artifact names.

### 14.1. Release readiness (MUST for maintained deliveries)

Release/delivery records:

- Exact revision/tag or immutable snapshot and dependency lock; supported environment and install/run instructions.
- Versioned configs, required artifact/model/data IDs and integrity; test/gate results including skipped or unrun required validation.
- Acceptance criteria/measured results, unresolved defects/limitations; documentation, change summary, compatibility/migration and approved license notices.
- Storage, access constraints, owner and recovery/rollback when relevant.

Research delivery includes scripts/config/metadata reproducing reported tables/plots, final result run IDs, evaluator and baseline protocol. Record unmet criteria; no post-measurement changes without approval/traceability. A paper PDF alone is not reproducible software delivery. Freeze release, retain exact artifacts and verify clean-environment installation/reproduction. Explicitly approved partial delivery must not be labeled fully validated.

## 15. AI-assisted development and automation

Generated code follows Code Style and ordinary gates. `AGENTS.md` or equivalent SHOULD define purpose, standards, commands, permitted write scope/protected files, data/security restrictions, tests and reporting.

- Author/reviewer owns changes: check dependencies, APIs, tests, licenses and claims; reject broad suppressions and fabricated validation. Agents cannot alter acceptance criteria, splits, canonical artifacts, external access, CI or security without authorization. Separate experiments from unrelated refactors.
- Never provide secrets/restricted data outside approved boundaries; installation does not imply authorization. Record material automated changes, actual checks, failures/unrun checks, limitations and follow-ups. Keep reproducible commands/scripts when useful; routine raw chat transcripts are not required.

## 16. Exceptions, legacy migration and governance

### 16.1. Exceptions (MUST)

MUST deviations require approved exceptions before acceptance; SHOULD deviations need proportionate rationale, e.g. review record. Scope narrowly; never waive entire paths/all checks for convenience. Maintain durable records (`docs/exceptions.md`, issue or equivalent) with rule/version, scope, reason/risk, compensating checks, owner/approval, review/expiry and removal condition. Temporary exceptions MUST have owner/review/removal plan; permanent compatibility exceptions need ongoing justification.

| Field | Example |
|---|---|
| Rule | Code Style v0.4.2 §7.3 |
| Scope | `src/project_name/legacy/parser.py` only |
| Reason | Untyped third-party legacy integration |
| Compensating control | Parser regression and boundary tests |
| Owner/approval | Named maintainer/project reviewer |
| Review | Next maintenance milestone; remove after typed adapter |

Specific local diagnostics may be justified in code (§7.3 Code Style); systemic exemptions, disabled gates or persistent overrides need project records. Vendor/generated exclusions require provenance, not ordinary handwritten-code exceptions.

### 16.2. Adoption of existing projects

Do not require mass rewrites before useful work. Inventory violations, baseline and agree migration; apply to new/changed code with scoped legacy exceptions. Prevent debt growth (no expanding ignored modules/new unchecked paths); fix affected legacy when practical and separate mass formatting from functional changes.

Review exceptions/toolchain periodically or at major releases. Pin standard versions and adopt updates deliberately. Changes to standards should be reviewed by relevant software, ML, numerical/DSP and project/security representatives as needed.

---

## Appendix A. Reference configuration profile

Illustrative **Python 3.11 / uv / src-layout** profile; adapt names, paths, versions and dependencies. Not a universally tested drop-in configuration: select compatible tools, lock and verify checks. One reference implementation lives here, not in Code Style.

### A.1. `pyproject.toml` — relevant sections

Merge with actual metadata/build config; declare runtime dependencies and a `dev` group with compatible Ruff, mypy, pytest; commit lock. Add backend for distributable packages and select existing paths. Not a complete installable package definition.

```toml
[project]
name = "project-name"
version = "0.1.0"
requires-python = ">=3.11,<3.12"

[tool.ruff]
target-version = "py311"
line-length = 100
force-exclude = true
include = ["*.py", "*.pyi"]
unsafe-fixes = false
extend-exclude = ["notebooks"]

[tool.ruff.format]
quote-style = "double"
indent-style = "space"
line-ending = "lf"
skip-magic-trailing-comma = false

[tool.ruff.lint]
select = [
  "E", "W", "F", "I", "N", "UP", "B", "C4", "SIM", "RUF",
  "D", "ANN", "PTH", "RSE", "RET", "TID", "TC", "ARG", "PIE", "PT", "G",
]
ignore = [
  # Formatter conflicts: indentation and docstring formatting.
  # https://docs.astral.sh/ruff/formatter/#conflicting-lint-rules
  "W191", "E111", "E114", "E117", "D203", "D206", "D300",
  # Google docstring convention: first-line summary rather than D213.
  "D213",
  # Department policy: module/package docstrings are optional;
  # constructors may be documented on the class instead.
  "D100", "D104", "D107",
]

[tool.ruff.lint.pydocstyle]
convention = "google"

[tool.ruff.lint.flake8-tidy-imports]
ban-relative-imports = "parents"

[tool.ruff.lint.per-file-ignores]
"tests/**/*.py" = ["D"]
# Deliberate math-name exceptions should target specific files or lines.
# Example only, if needed: "src/project_name/linear_algebra.py" = ["N803", "N806"]

[tool.mypy]
python_version = "3.11"
strict = true
check_untyped_defs = true
warn_unused_ignores = true
show_error_codes = true
files = ["src", "tests", "scripts", "research"]
exclude = ["(^|/)notebooks/"]

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "--strict-markers --strict-config"
# pytest >= 9.0; use xfail_strict = true for older supported pytest.
strict_xfail = true
# Recommended production policy; enable with targeted approved exceptions.
# filterwarnings = ["error"]
markers = [
  "integration: tests interacting across subsystem boundaries",
  "slow: tests excluded from the fast gate by explicit selection",
  "gpu: requires an approved supported GPU environment",
  "hardware: requires the designated physical target",
]
```

Notes:

- Align `requires-python`, Ruff target, mypy, runtime selector and CI. The upper bound suits this application profile, not all libraries.
- `include` selects `.py`/`.pyi`; notebooks are excluded, including Python files under designated notebook directories via `extend-exclude`. `force-exclude` also applies to paths passed by hooks. Adapt only justified exploration/vendor/generated paths, not all `research/`; inspect resolved rules and formatter warnings on upgrades.
- Ignores distinguish formatter conflicts, docstring convention and department policy; consult [Ruff conflicts](https://docs.astral.sh/ruff/formatter/#conflicting-lint-rules). `E501` intentionally stays enabled: formatting does not guarantee line length; justify unavoidable long lines locally.
- Module/package docstrings are optional; tests may omit docstrings, not typing. Do not blanket-disable `ANN`/`ARG`: use `pytest.mark.usefixtures` for side-effect fixtures or narrow unused-argument suppressions. If `S101` is selected, exempt test assertions narrowly. Preserve private contracts, mathematical context, runtime introspection and required override signatures (`TC`/`ARG`).
- pytest 9+ uses `strict_xfail`; pytest 8 uses `xfail_strict`. Enable `filterwarnings = ["error"]` for production when feasible; shared research starts with visible warnings. Review narrow justified filters periodically.
- Python 3.11 maintained code importing `@override` needs direct runtime `typing_extensions`; use `typing.override` only for minimum 3.12+.
- Strict mypy uses `files` without explicit paths; update it for new maintained locations. Exclusions affect discovery, not necessarily followed imports; do not import disposable exploration. Approved test/legacy exceptions use real module names, not path globs; mirror only necessary lint relaxation.

```toml
# Example of an approved temporary exception, not enabled by default.
[[tool.mypy.overrides]]
module = ["project_name.legacy.parser"]
ignore_errors = true
# Record owner, approval, compensating tests and removal plan in docs/exceptions.md.
```

For approved unannotated tests relax `disallow_untyped_defs` / `disallow_incomplete_defs` and matching `ANN` only for affected modules/files; keep `check_untyped_defs = true`, avoid blanket `ignore_errors`.

### A.2. `.editorconfig`

Editor defaults; Ruff controls Python formatting. Adapt non-Python defaults to format-specific requirements.

```ini
root = true

[*]
charset = utf-8
end_of_line = lf
insert_final_newline = true
trim_trailing_whitespace = true
indent_style = space
indent_size = 4

[*.{yaml,yml,json,toml}]
indent_size = 2

[*.md]
trim_trailing_whitespace = false

[Makefile]
indent_style = tab

[*.mk]
indent_style = tab

[*.py]
indent_size = 4
max_line_length = 100

[*.pyi]
indent_size = 4
max_line_length = 100
```

### A.3. `.pre-commit-config.yaml`

Local check-only hooks use the **same locked environment** as CI, avoiding separate tool versions/public GitHub access. Install uv/pre-commit via approved documented workflow. Hooks do not replace CI.

```yaml
repos:
  - repo: local
    hooks:
      - id: ruff-check
        name: Ruff lint
        entry: uv run --locked ruff check
        language: system
        types_or: [python, pyi]
      - id: ruff-format-check
        name: Ruff format check
        entry: uv run --locked ruff format --check
        language: system
        types_or: [python, pyi]
      - id: mypy
        name: mypy strict
        entry: uv run --locked mypy
        language: system
        types_or: [python, pyi]
        pass_filenames: false
```

Optional approved hooks: whitespace, newline, YAML/TOML, conflict/secret/large-file checks. Pin versions and document fixture/asset exceptions; preserve Markdown hard breaks. Official Ruff hooks, if used instead, must match environment version. Format/safe-fix explicitly.

### A.4. `Makefile`

Recipes require tabs. Assumes declared uv dev group and mypy scope; adapt fast/slow/hardware marker selection to acceptance policy. Unmarked tests belong to default gate.

```makefile
.PHONY: check lint format-check type-check test format test-integration build

check: lint format-check type-check test

lint:
	uv run --locked ruff check .

format-check:
	uv run --locked ruff format --check .

type-check:
	uv run --locked mypy

test:
	uv run --locked pytest -m "not (integration or slow or gpu or hardware)"

format:
	uv run --locked ruff check --fix .
	uv run --locked ruff format .

test-integration:
	uv run --locked pytest -m "integration and not (gpu or hardware)"

build:
	uv lock --check
	uv build
```

Add slow/GPU/hardware and clean-install smoke commands as required. `build` needs packaging metadata; reproducible isolated builds require pinned build requirements or approved constraints (runtime lock alone is insufficient). No matching optional tests is not a pass; omit inapplicable gate or report accurately. CI first checks `uv lock --check` and provisions `uv sync --locked`.

### A.5. `.gitignore` — example

```gitignore
.venv/
__pycache__/
*.py[cod]
.pytest_cache/
.mypy_cache/
.ruff_cache/
.coverage
htmlcov/
.ipynb_checkpoints/
build/
dist/
*.egg-info/
.env
.env.*
!.env.example
/data/
/runs/
/artifacts/
/configs/local/
```

Use sanitized `.env.example` only if needed. Never ignore locks or versioned config. Root-scoped paths avoid ignoring import packages such as `data`. `.gitignore` is neither secret scanner nor access control.

## Appendix B. Checklists

### New maintained project

- [ ] Owner, scope, profiles, standard versions declared.
- [ ] Supported environment and approved dependencies documented; lock committed.
- [ ] Quick start, commands, source/test layout and artifact paths defined.
- [ ] Non-mutating source/test gates work in supported environment.
- [ ] Config/input validation, representative tests and data/security policy defined.
- [ ] Evaluation/benchmark protocol and run metadata defined where relevant.

### Material research run or result

- [ ] Code/snapshot, config, environment, input/split and seed provenance recorded.
- [ ] Protocol and baseline fixed; no undisclosed final-test tuning.
- [ ] Relevant numerical/ML/DSP checks and comparisons executed.
- [ ] Metrics, variability, logs, artifacts and limitations saved to approved storage.
- [ ] Exact run traceable and reproducible within stated guarantees.

### Merge or delivery

- [ ] Source review and applicable project gates completed.
- [ ] Changes, exceptions, actual validation and unrun checks recorded.
- [ ] Release package/target validated, artifacts frozen and checksummed as appropriate.
- [ ] Acceptance criteria assessed honestly; unmet criteria/risks visible.
- [ ] Docs, access restrictions, provenance and retention verified.

## References (informative)

- [Python packaging user guide](https://packaging.python.org/)
- [uv project workflow](https://docs.astral.sh/uv/guides/projects/) and [locking/syncing](https://docs.astral.sh/uv/concepts/projects/sync/)
- [Ruff configuration](https://docs.astral.sh/ruff/configuration/), [settings](https://docs.astral.sh/ruff/settings/) and [formatter](https://docs.astral.sh/ruff/formatter/)
- [mypy configuration](https://mypy.readthedocs.io/en/stable/config_file.html)
- [pytest documentation](https://docs.pytest.org/) and [configuration reference](https://docs.pytest.org/en/stable/reference/reference.html)
- [PEP 698 — Override Decorator](https://peps.python.org/pep-0698/)
- [pre-commit documentation](https://pre-commit.com/)
- [PyTorch reproducibility](https://docs.pytorch.org/docs/stable/notes/randomness.html)

Normative requirements remain the two versioned standards and applicable organizational policy.
