# Python code style

**Status:** proposed v0.4.2, December 2026. **Supersedes:** v0.4.1.

**Companion:** [Project Style v0.4.2](project_style_v0.4.2_en.md). **Scope:** Python libraries, applications, tests, research, ML, numerical algorithms and DSP.

> **MUST / MUST NOT** — mandatory; violations block acceptance unless an exception is approved. **SHOULD / SHOULD NOT** — default practice; justify deviations proportionately. **MAY** — optional.

## 0. Scope and applicability

Code Style governs Python source: formatting, names, interfaces, types, comments, control flow, numerical contracts, errors, tests and source review. Project Style governs repositories, environments, tool versions, platforms, CI, datasets, experiment records, artifacts and delivery. Each takes precedence in its own scope; correctness, security, confidentiality and external requirements take precedence over style. Profiles and approved exceptions follow Project Style; do not silently weaken either standard. Examples and reference configurations are informative.

### 0.1. Code profiles

| Requirement | Production | Shared research | Exploration |
|---|---|---|---|
| Readability, naming, formatting | MUST | MUST | SHOULD |
| Ruff lint/format | MUST | MUST | SHOULD |
| Strict mypy, annotated interfaces | MUST | MUST | SHOULD |
| Public API docstrings | MUST | MUST | SHOULD |
| Numerical/data contracts | MUST | MUST | MUST where relevant |
| Correctness, safe resources, confidentiality | MUST | MUST | MUST |
| Style of existing tests | MUST | MUST | SHOULD |
| Human review of changed shared code | MUST | MUST | SHOULD |

- **Production:** maintained libraries, reusable tools, applications, deployed/delivered code.
- **Shared research:** maintained experiments, reusable scripts, reference models and code supporting reported results; default for shared R&D.
- **Exploration:** explicitly delimited, isolated disposable work; neither a maintained dependency nor the sole reproducible basis of a delivered result. Before reuse, promote it to the destination profile and pass its project gates (MUST).

Unless relaxed above or by approved exception, normative rules apply to every profile. Vendor/generated and untouched legacy code follow Project Style exceptions; research alone is not an exemption.

### 0.2. Language and conventions

Use English for identifiers, comments, docstrings, diagnostics and developer logs (MUST). User-facing text may be localized; preserve external names, protocol fields, labels and scientific symbols required for interoperability. Follow the declared Python version; examples target 3.11+.

## 1. Readability, whitespace and comments

Prefer clear data flow and cohesive functions to clever brevity or speculative abstraction. A reader should understand the code without its author or an agent; passing CI is not enough.

### 1.1. Vertical whitespace (MUST)

- Separate distinct logical stages at the same indentation level with **one** blank line: preparation, validation, computation, I/O, state updates and result construction, as applicable. Apply this inside loops and branches too.
- Keep related statements together: a guard and its error, a loop and its body, a `try` and its handlers, an `if` and its alternatives. Separate completed guards/error-handling stages from the normal path.
- Separate a final return only if it forms a distinct stage. Do not insert blank lines after every statement, directly after block headers or mechanically after docstrings; do not invent stages in short functions.
- Let the formatter handle top-level spacing and syntax; do not align assignments/comments with padding.

### 1.2. Comments (SHOULD; MUST for material hidden assumptions)

- Explain non-obvious intent, rationale, invariants or meaningful stages above the relevant block, preferably in one sentence. A stage label such as `# Match detections without using predicted character labels.` is legitimate even if each operation is clear.
- If a comment starts a new stage, place one blank line before it and none after it. Do not narrate obvious statements, repeat names/docstrings, number each step, use decorative separators or force one comment per paragraph.
- Document material tensor layouts, coordinates, numerical tricks, loss normalization, gradient behavior, hardware assumptions and workaround conditions (MUST). Cite nontrivial borrowed algorithms and explain material departures.
- Update comments with the code. TODOs SHOULD state the problem and link maintained debt to tracking; do not retain commented-out implementations as history.

### 1.3. Formatting (MUST)

Ruff is the canonical formatter: four spaces, UTF-8, LF, double quotes, final newline, 100-character target and magic trailing commas. Prefer automatic wrapping to manual alignment. Preserve string contents; narrowly justify unavoidable long literals, URLs or scientific expressions. Keep mass formatting separate from functional changes.

## 2. Naming and mathematical notation

### 2.1. General naming (MUST)

| Element | Convention | Examples |
|---|---|---|
| Files/modules | `snake_case` | `fir_filter.py`, `loss_utils.py` |
| Classes/exceptions | `PascalCase` | `FirFilter`, `BundleError` |
| Functions/methods/variables/parameters | `snake_case` | `compute_spectrum`, `sample_rate_hz` |
| Module constants | `UPPER_SNAKE_CASE` | `DEFAULT_TIMEOUT_S` |
| Private implementation | Leading underscore | `_parse_header` |
| Type variables/aliases | Conventional descriptive names | `T`, `RealArray` |

- Name modules by responsibility, even if they contain one class. Package/distribution names follow Project Style. Treat acronyms as words in compound class names (`DspPipeline`, `HttpServer`); established stand-alone `FFT` and required inherited names are allowed.
- Never use bare `l`, `O`, `I`; prefer `identity`, `current_a`, `in_phase`. Public wrappers/private implementations may share a stem if clear; avoid similar names for unrelated concepts.
- Use meaningful predicates (`is_valid`, `has_samples`), distinct collection/element names and informative names instead of `data`, `result`, `tmp` when context is not obvious. Avoid shadowing built-ins, imports and unrelated outer names; justify double-underscore name mangling.

### 2.2. Mathematical notation

- Short names (`x`, `A`, `H`, `X`) MAY follow familiar equations in a narrow, clear context; common notation needs no citation. Cite nontrivial borrowed algorithms (MUST), explain symbols and departures, disambiguate outside that context (`transfer_response`, `design_matrix`). Keep conventions consistent; document rank/axes if distinguished by case.
- Identify units in names or typed contracts when confusion is possible (`fs_hz`, `duration_s`, `phase_rad`, `velocity_m_s`); convert normalized/physical units explicitly.
- Prefer ASCII (`alpha`, `sigma`); Unicode identifiers SHOULD NOT be introduced without narrow justification. Public APIs MUST use ASCII unless external requirements dictate otherwise. Local mathematical-name lint exceptions (`N803`/`N806`) are allowed with context, not department-wide.

## 3. Expressions and control flow

- Assign independent concepts separately; natural tuple unpacking is fine. Name intermediate values when nesting, chains, comprehensions or conditions obscure data flow; do not split obvious expressions for length alone.
- Prefer early guards and direct conditions. Distinguish `None` from valid falsy values; use `is None`/`is not None`, not identity for numeric/string equality. For arrays/tensors use explicit elementwise comparisons and reductions, not ambiguous truthiness.
- Use comprehensions for simple transformations, loops for complex validation, branching, side effects or error context. Avoid unrelated semicolon-separated operations, nested ternaries and side-effect-only comprehensions.
- Avoid duplicate expensive/side-effectful evaluation. Style-only changes preserve order, short-circuiting, exception scopes and numerical behavior.
- Give functions one coherent responsibility. Split for clearer operations/contracts, not arbitrary line counts; avoid trivial wrappers and speculative frameworks.

## 4. Functions and contracts

### 4.1. Interfaces

- Annotate parameters/returns (§7); document non-obvious preconditions, results, errors, state changes and units, not obvious types. Prefer explicit dependencies through arguments, constructor injection or owned objects over unrelated globals/singletons.
- Prefer keyword-only ambiguous optional controls, e.g. `normalize(x, axis=1, epsilon=...)`. Avoid long unrelated Boolean flag lists; group coherent settings in typed configuration.
- Keep return type/meaning consistent. Do not interchange `False`, `None` and empty collections to hide failures; `None` denotes documented legitimate absence.
- Mutable defaults are forbidden: use `None` with initialization or a default factory. Never validate external input/config/files/network data using `assert` (removed under optimization). Validate at the owning boundary; internal hot paths may rely on documented validated invariants.

### 4.2. Mutation, aliasing and ownership (MUST)

- Never unexpectedly mutate caller arguments, shared state or external resources. State mutation in the contract and preferably the name (`update_state`, `append_record`, framework trailing `_`). Prefer new values when mutation is unnecessary; avoid pointless defensive copies and respect autograd/shared storage.
- For arrays/tensors document relevant copy/view/aliasing, in-place operations, transfers and whether the caller can mutate the result. A slice, reshape or conversion need not copy.
- Define resource ownership/lifetime for files, streams, iterators, handles and device buffers; close caller-owned resources only after explicit transfer.

## 5. Classes and object design

- **MUST:** establish valid state at initialization, explicit transitions and predictable instance attributes; avoid accidental shared mutable class attributes.
- **SHOULD:** keep constructors cheap and unsurprising; prefer named factories for expensive/fallible loading, connections or fitting. Framework initialization (e.g. network layers) is legitimate. Prefer composition unless substitutability or a framework requires inheritance; avoid speculative bases, factories and registries.
- Use `dataclass` for coherent records when useful, `frozen=True` for immutable field bindings (not deep immutability), explicit invariant checks and `field(default_factory=...)` for mutable defaults. Properties SHOULD be cheap and free of surprising effects; use methods for expensive computation, I/O and transitions.
- Respect public/private boundaries; justify access to another object's private state. Preserve inherited contracts and annotate overrides; use `@override` when practical: `typing.override` for minimum Python 3.12+, `typing_extensions.override` for 3.11. Declare the backport as a direct runtime dependency if imported by maintained source.
- Prefer module functions to classes that merely group unrelated static methods; avoid surprising operator overloads/magic methods.

## 6. Modules, imports and docstrings

### 6.1. Module structure (SHOULD)

Default order: optional module docstring, future imports, grouped imports, constants/type aliases, public data structures, public API/private helpers, entry-point guard. Keep related definitions together when clearer; no mandatory size/alphabet order.

### 6.2. Imports and import-time behavior

- Prefer absolute project imports; sibling imports are allowed, avoid parent-relative imports. Group stdlib, third-party and first-party; let Ruff sort. No wildcard imports except justified compatibility layers. Use `TYPE_CHECKING` only when runtime access is unnecessary; preserve introspection and annotation resolution.
- Resolve cycles through responsibility boundaries; local imports are allowed for optional dependencies, measured startup cost or documented framework constraints.
- Keep `__init__.py` small (SHOULD), with explicit exports (`__all__`, re-export aliases) where relevant. Imports MUST NOT trigger surprising effects: no expensive work, global service configuration, network, training or filesystem writes. Declarations, constants and required lightweight registration are fine. Execute scripts under `if __name__ == "__main__":` or declared entry points.

### 6.3. Docstrings

Use concise English Google-style docstrings for maintained public functions/classes; private functions need them for non-obvious contracts. One sentence suffices for trivial APIs. Module/package docstrings are optional; add them for non-obvious responsibility or shared conventions. Document significant constructor contracts on the class or constructor, not both.

For nontrivial APIs use `Args:`, `Returns:`, `Raises:` or `Yields:` as relevant; state material units, shapes, dtype/device, mutation, meaning and failures. Scientific formulas/references are welcome. Avoid empty boilerplate or guarantees not enforced by code or documented preconditions.

## 7. Type annotations and static analysis

### 7.1. Type policy (MUST)

- Annotate maintained public/internal interfaces and returns; infer obvious locals, annotate where useful. Use syntax compatible with the minimum runtime (`list[T]`, `dict[K,V]`, `X | None` on 3.11+). Ruff checks style/defect patterns; mypy checks types; neither replaces runtime validation, tests or review.
- Use strict mypy for maintained code, including tests/shared research. Tests may omit docstrings when names explain behavior; annotations remain the default. Approved narrow annotation exceptions retain body checking (`check_untyped_defs = true`).
- Avoid `Any` at owned interfaces. Treat dynamic/untrusted data as `object` or an appropriately broad type, validate and narrow. `TypedDict`, `cast` and annotations do not validate at runtime. Justify casts by real contracts; use narrow workarounds/typed adapters for recurring third-party gaps.

### 7.2. Choosing types

| Need | Preferred approach |
|---|---|
| Read-only sequence/mapping | `Sequence[T]`, `Mapping[K, V]` |
| Iteration | `Iterable[T]` / `Iterator[T]` |
| Required mutation | Mutable concrete type or ABC |
| Record/configuration | `dataclass`, validated model |
| Dictionary with known fields | `TypedDict` + boundary validation |
| Limited modes | `Literal`, `Enum` |
| Behavioral interface | `Protocol` |
| NumPy array | `numpy.typing.NDArray` with scalar dtype |
| Framework tensor | Tensor type + shape/dtype/device contract |
| No meaningful return | `None` |

Prefer simple types to elaborate generic hierarchies. Framework shape/device contracts often require documentation and runtime/test checks beyond static types.

### 7.3. Suppression and legacy (MUST)

Never add `noqa`, `type: ignore`, formatter disabling or casts just to pass checks. Use specific codes, narrow scope and reasons; shared policy exceptions belong in project configuration. Record module exemptions for legacy or external typing via Project Style. Do not expand untyped islands: fix types or move new functionality to checked modules; unavoidable temporary expansion requires approval.

## 8. Errors, I/O and logging

- Fail clearly on invalid data, missing artifacts or unsupported modes with specific exceptions. No silent repair or swallowed errors. Keep `try` narrow; catch only failures you can handle/translate and preserve causes (`raise ... from exc`). Broad catches only for boundary reporting/cleanup, not normal flow; never catch `BaseException` to suppress cancellation/termination.
- Use context managers for files, locks and resources, or `try/finally`; clean up partial failures. Use `pathlib.Path`, explicit paths and UTF-8; no workstation-specific absolute paths or implicit working-directory assumptions unless declared in CLI contract.
- Libraries use `logging.getLogger(__name__)`; never configure root/global policy or output handlers (`NullHandler` allowed). Applications configure once at the entry point/boundary, respecting host ownership. CLI diagnostics/progress go to stderr, intended output to stdout.
- Levels: `DEBUG` details, `INFO` lifecycle, `WARNING` recoverable anomalies, `ERROR` failures. Avoid duplicate logging; use lazy `%` arguments in logging and f-strings for ordinary strings. Never expose secrets, credentials or sensitive samples in code/configs/logs/errors; avoid dumping full records.
- Atomically replace finalized critical outputs when supported (same-filesystem temporary file + `os.replace`); clean up failures. Atomic rename alone is not crash durability; Project Style defines required flush/fsync and backend guarantees.

## 9. Testing style

How tests are written belongs here; inventory, coverage and execution gates belong to Project Style §8.

- **MUST:** name expected behavior/condition meaningfully; keep tests independent of order, other outputs and uncontrolled globals. Failures must be actionable: direct assertions with useful context, no broad catches, unconditional skips or assertions unrelated to results.
- **SHOULD:** arrange–act–assert in logical paragraphs; test observable contracts, not incidental implementation. Use fixtures, `tmp_path`, parameterization and scoped mocks at real boundaries; avoid oversized fixtures hiding inputs.
- **MUST:** control relevant randomness and restore changed environment/RNG/framework state where appropriate. Ordinary unit tests must not depend on public internet, arbitrary sleeps, execution order or undeclared hardware.
- **MUST:** use exact comparisons or explicit justified absolute/relative tolerances. Compare shapes and contractual dtype/device before approximate comparison; non-finite equality must be intentional.
- **SHOULD:** cover valid, boundary, invalid and regression cases with analytical or independent references; do not use the function itself or a duplicate implementation as sole oracle.
- Use `pytest.raises(ExpectedError, match=...)` when message matters. `match` is regex search; escape literal metacharacters with `re.escape` and anchor full matches. Test `assert` is allowed (§4 forbids runtime input validation). Mark slow/integration/hardware tests per project policy; never turn failures into silent skips/xfails; track expected failures and reasons.

## 10. Numerical and scientific code

### 10.1. Numerical contracts (MUST where relevant)

At the owning interface define input/output meaning, shape/axes, coordinates, units, dtype/device, precision/accumulation, domain and boundary behavior once, not at every statement.

- Make casts, broadcasting and reductions intentional; no silent precision loss, discarded imaginary parts, integer truncation or changed reduction order where significant.
- Define behavior for zero denominators/norms, empty inputs, invalid log/root domains, overflow/underflow. Justify tolerances/epsilon mathematically or numerically; never add epsilon just to hide invalid data.
- Choose algorithms for conditioning/dynamic range; prefer solving systems over explicit inverse when solving is the goal. Use stable primitives. Exact comparison suits discrete values/exact invariants; approximate comparisons need scale- and precision-appropriate tolerances, not one universal value.
- Define coordinate axes/order, index origin, pixel centers vs edges, interval inclusivity, normalization and transform direction when relevant.

### 10.2. NaN and Inf (MUST)

Public numerical APIs reject non-finite input by default at the owning validation boundary. Propagation, masking or replacement must be explicit and algorithmically justified. NaN is unordered and unequal to itself; infinities have ordered comparisons except with NaN. Do not silently substitute or conflate them.

Avoid repeated scans in hot paths; rely on validated invariants or debug checks. Account for GPU synchronization from host-visible reductions. Finite inputs can still produce non-finite intermediates/results; define overflow and invalid-output behavior where relevant. Suppress numerical warnings only when the expected condition is established.

### 10.3. Randomness and references

Prefer owned RNGs/explicit PRNG keys; never reset global RNGs inside reusable functions. Document stochastic, approximate or deterministic behavior under stated conditions; record seeds/flags in project metadata, not scattered literals. Keep scientific sources, approximations and protocol departures traceable to code.

## 11. ML-specific conventions

- At non-obvious tensor boundaries define layouts (`[B,C,H,W]`, `[T,B,F]`), logits/probabilities/labels, mask polarity, boxes/coordinates, padding, valid lengths, normalization and dtype/device. Avoid repeating unchanged obvious shapes.
- Make train/eval mode, gradient tracking/detachment, freezing, reduction denominators, ignore indices, accumulation and mixed precision intentional. `eval()` is not gradient disabling. Do not silently change caller-owned model mode; restore when needed.
- Separate models, data, losses, evaluation and orchestration. Avoid hidden mutable globals for optimizer, criterion, device, seeds or config; explicit framework state is fine. Validate experiment combinations; formula constants may stay in code. Never silently substitute models/devices/datasets/checkpoints/preprocessing.
- Document label mapping, pre/postprocessing, inference thresholds and output semantics. Metrics define matching, aggregation, denominators and edge cases; splits, versions and tuning restrictions follow Project Style §9.
- Vectorize when semantics are preserved; avoid unnecessary transfers, host synchronization, mutation of tensors needed by autograd and hidden precision changes. Specify distributed global/per-device batch sizes, loss/metric aggregation, sampler behavior and write ownership; record runtime choices in run metadata.

## 12. DSP and fixed-point conventions

- **MUST:** specify real/complex dtype, signedness, bit width, accumulation dtype and expected dynamic range at relevant boundaries.
- **MUST:** define Hz/normalized frequency, radians/degrees, sample index/time, sampling rate, complex exponential sign and FFT bin order. For spectra specify normalization, one/two-sided convention, amplitude/power/PSD scaling and dB reference as applicable.
- **MUST:** define filter state, initial conditions, causal/zero-phase operation, padding, delay/group-delay compensation and output length. Streaming contracts specify chunks, state and reset; do not silently restart filters per chunk.
- **SHOULD:** separate design (coefficients/windows/transforms) from application (filtering/resampling/spectral estimation); use stable forms such as SOS for IIR when appropriate. **MUST:** validate finite positive sampling rate, cutoff relative to Nyquist, positive integer order, valid rates/lengths and other algorithm parameters at the owning boundary.
- **MUST:** fixed-point/quantization specifies total width, signedness, fractional bits or scale/zero-point, representable range, rounding/tie rule, saturation/wrap, accumulator width, shifts/rescaling and overflow policy. Define bit order/endianness where relevant and the meaning of Q notation.
- Bit-exact claims require an arithmetic/state contract and project reference/tests. Do not label floating-point approximations bit-exact.

## 13. Performance and memory

- Prefer correct clear code until optimization has demonstrated need. Measure claims under documented conditions (Project Style §10); verify semantic/numerical equivalence with justified tolerances and document intentional quality/latency/memory trade-offs.
- Avoid needless copies, allocations, Python loops over large arrays and repeated work when clearer efficient alternatives exist. No speculative micro-optimization at readability's expense.
- Make transfers, synchronization and materialization visible; `.item()`, `.cpu()` and host-visible GPU conditions may synchronize. Time asynchronous operations correctly. Document relevant aliasing, contiguity/layout, cache assumptions, buffer lifetimes and memory complexity; no unbounded hidden global caches.

## 14. Concurrency and resource ownership

- **MUST:** define ownership of shared mutable state/resources, synchronization and worker termination. Single-thread correctness and the GIL do not establish thread safety.
- Use bounded pools/queues and explicit timeouts when appropriate. Propagate worker failures, observe futures/tasks and clean up locks, processes and temporary files on failure/cancellation.
- Avoid blocking I/O in async paths without offload or explicit contract; preserve cancellation. Document process start methods, device contexts, stream/event ordering and per-worker RNG when relevant. Platforms/scheduling belong to Project Style.

## 15. Secure Python constructs

- Never embed secrets or sensitive data in maintained source, defaults, tests or diagnostics; use approved project mechanisms.
- Never deserialize untrusted pickle-like/executable model payloads. Prefer data-only or restricted loaders; trusted executable artifacts require approved policy. Even safe formats need schema/size/resource validation where relevant.
- No `eval`, `exec` or dynamic imports on untrusted input; use explicit parsers/registries and safe external YAML loading. Prefer subprocess argument lists without shell; validate arguments, timeouts and errors. Never concatenate untrusted input into shell/query strings; use parameterized APIs.
- Validate paths at trust boundaries (traversal, symlinks, archive extraction); use explicit safe destinations, avoid unexpected overwrite/deletion. Do not weaken TLS, authentication or access checks; report security failures without sensitive internals.

## 16. Tooling and automated source checks

Ruff is the canonical formatter/linter and mypy the static checker for maintained Python. Pin compatible versions per project (Project Style §5–8); runtime/platform and versions are not source-style rules.

Recommended stable Ruff families: `E`, `W`, `F`, `I`, `N`, `UP`, `B`, `C4`, `SIM`, `RUF`, `D`, `ANN`, `PTH`, `RSE`, `RET`, `TID`, `TC`, `ARG`, `PIE`, `PT`, `G`. Review changes on upgrades and resolve [formatter conflicts](https://docs.astral.sh/ruff/formatter/#conflicting-lint-rules) explicitly: do not duplicate competing indentation, docstring spacing, quote or comma rules. Keep `E501`: it is compatible but can report unavoidable long lines after formatting; justify exceptions narrowly.

`G` checks logging, not ordinary string construction: `logger.info("count=%s", count)` is lazy; `logger.info("count=%s" % count)` and `logger.info(f"count={count}")` eagerly format. Use ordinary f-strings outside logging. Narrow `TC`/`ARG` exceptions may protect framework contracts; never alter runtime behavior merely to silence them.

Start from the companion `pyproject.toml` (optional module/constructor docstrings, math-name exceptions, notebook exclusions). Do not enable all rules blindly or apply unsafe fixes. Validate against pinned tools and actual source; CI checks are non-mutating, local safe fixes require review.

## 17. Readability review and generated code

After formatting, re-read each changed function/test: are stages apparent, related statements grouped, comments sparse but informative, names/contracts meaningful, behavior/numerics/safety preserved? Successful Ruff/mypy checks do not replace semantic review. Do not automate comment counts, blank-line density or function-length quotas.

AI-assisted code meets the same requirements; author/reviewer owns correctness, licensing, confidentiality and tests. Reject fabricated APIs/checks, speculative abstractions, unnecessary dependencies, broad suppressions and hidden semantic changes. Distinguish style-only, functional and experimental changes; report unrun checks. Agent procedures belong in `AGENTS.md` or equivalent.

---

## Appendix A. Reference examples

Independent source examples with imports where practical; they do not replace project contracts or tests.

### A.1. Logical paragraphs, same behavior

Avoid:

```python
def parse_count(raw: str, maximum: int) -> int:
    """Parse a count in the inclusive range from zero to maximum."""
    if maximum < 0:
        raise ValueError("maximum must be non-negative")
    value = int(raw.strip())
    if not 0 <= value <= maximum:
        raise ValueError("count is outside the permitted range")
    return value
```

Prefer:

```python
def parse_count(raw: str, maximum: int) -> int:
    """Parse a count in the inclusive range from zero to maximum."""
    if maximum < 0:
        raise ValueError("maximum must be non-negative")

    value = int(raw.strip())

    if not 0 <= value <= maximum:
        raise ValueError("count is outside the permitted range")

    return value
```

Separate semantic stages, not every statement. One-stage calculations fit in one paragraph.

### A.2. Mathematical notation and numerical contracts

```python
import numpy as np
from numpy.typing import NDArray

RealArray = NDArray[np.float64]


def propagate_state(
    x: RealArray, a_matrix: RealArray, b_vector: RealArray, dt_s: float
) -> RealArray:
    """Apply one explicit Euler step to dx/dt = A x + b.

    Inputs are prevalidated: x and b have shape [N], A has shape [N, N],
    and dt_s is positive. Float64 arithmetic; no input mutation.
    IEEE non-finite values propagate.
    """
    derivative = a_matrix @ x + b_vector

    return x + dt_s * derivative
```

`x` follows the equation; `a_matrix` avoids a lint exception. This internal kernel assumes validated preconditions, not external input.

### A.3. DSP validation and design/application separation

```python

import numpy as np
from numpy.typing import NDArray

RealArray = NDArray[np.float64]


def moving_average_coefficients(length: int) -> RealArray:
    """Design a unity-DC-gain FIR moving average of positive integer length."""
    if length < 1:
        raise ValueError("length must be positive")

    return np.full(length, 1.0 / length, dtype=np.float64)


def apply_fir(signal: RealArray, coefficients: RealArray) -> RealArray:
    """Apply a causal FIR with zero initial state and output length len(signal).

    Inputs are nonempty finite 1-D float64 arrays. The returned array owns
    its data. Overflow/non-finite output is rejected.
    """
    if signal.ndim != 1 or coefficients.ndim != 1:
        raise ValueError("signal and coefficients must be one-dimensional")
    if signal.size == 0 or coefficients.size == 0:
        raise ValueError("signal and coefficients must be nonempty")
    if signal.dtype != np.float64 or coefficients.dtype != np.float64:
        raise ValueError("float64 inputs are required")
    if not np.all(np.isfinite(signal)) or not np.all(np.isfinite(coefficients)):
        raise ValueError("signal and coefficients must be finite")

    with np.errstate(over="raise", invalid="raise"):
        result = np.convolve(signal, coefficients, mode="full")[: signal.size].copy()

    if not np.all(np.isfinite(result)):
        raise FloatingPointError("non-finite FIR output")

    return result
```

Batch FIR, not streaming: independent calls reset state. Validate parameters in design; typed `length` assumes an integer, so external config parsers must validate its type.

### A.4. Mutation and ownership

```python
def append_value(values: list[float], value: float) -> None:
    """Append value to the caller-owned list in place."""
    values.append(value)


def with_value(values: list[float], value: float) -> list[float]:
    """Return a new list with value appended; leave values unchanged."""
    return [*values, value]
```

Choose an explicit contract; do not hide mutation behind a pure-sounding name.

### A.5. Guard and short cohesive function

```python
def positive_values(values: list[float]) -> list[float]:
    """Return strictly positive values."""
    return [value for value in values if value > 0.0]
```

Empty input already yields an empty list; extra guard, temporary list or comment would not clarify the function.

### A.6. Typed external data boundary

```python
from typing import TypedDict


class Header(TypedDict):
    """Validated header fields."""

    schema_version: int


def parse_header(value: object) -> Header:
    """Validate the schema version of an externally supplied record."""
    if not isinstance(value, dict):
        raise ValueError("header must be a mapping")

    version: object = value.get("schema_version")
    if not isinstance(version, int) or isinstance(version, bool) or version < 1:
        raise ValueError("schema_version must be a positive integer")

    return {"schema_version": version}
```

`TypedDict` describes the result; validation establishes the contract. For wrong third-party stubs prefer a typed adapter and a specific ignore only for a diagnosed error (`# type: ignore[no-any-return]` on an affected return).

### A.7. ML mode, shape and explicit dependencies

```python
from collections.abc import Callable

import torch
from torch import Tensor, nn


def train_step(
    model: nn.Module,
    optimizer: torch.optim.Optimizer,
    criterion: Callable[[Tensor, Tensor], Tensor],
    inputs: Tensor,
    targets: Tensor,
) -> Tensor:
    """Perform one optimizer step and return the detached scalar loss.

    The caller owns model mode, device placement and precision policy.
    This function clears existing gradients; no gradient accumulation.
    Criterion must return a differentiable scalar loss.
    """
    optimizer.zero_grad(set_to_none=True)

    predictions = model(inputs)
    loss = criterion(predictions, targets)

    loss.backward()
    optimizer.step()

    return loss.detach()
```

`nn.Module.__call__` may be dynamically typed in installed stubs; a concrete interface/adapter improves static checking. Detached tensor return avoids host scalar extraction. Real models require specific input/output shape contracts and training mode set by the owning loop.

### A.8. Numerical handling and tests

```python
import numpy as np
import pytest
from numpy.typing import NDArray

RealArray = NDArray[np.float64]


def normalize_weights(weights: RealArray) -> RealArray:
    """Return finite nonnegative 1-D float64 weights normalized to sum one."""
    if weights.ndim != 1 or weights.size == 0 or weights.dtype != np.float64:
        raise ValueError("expected a nonempty one-dimensional float64 array")
    if not np.all(np.isfinite(weights)) or np.any(weights < 0):
        raise ValueError("weights must be finite and nonnegative")

    scale = float(weights.max())
    if scale == 0.0:
        raise ValueError("at least one weight must be positive")

    # Scaling before summation avoids overflow for large finite weights.
    scaled = weights / scale

    return scaled / scaled.sum(dtype=np.float64)


def test_normalize_weights_handles_large_values() -> None:
    weights = np.array([1e308, 1e308], dtype=np.float64)

    result = normalize_weights(weights)

    assert result.shape == weights.shape
    assert result.dtype == np.float64
    np.testing.assert_allclose(result, [0.5, 0.5], rtol=0.0, atol=1e-15)


def test_normalize_weights_rejects_zero_sum() -> None:
    weights = np.zeros(2, dtype=np.float64)

    with pytest.raises(ValueError, match="positive"):
        normalize_weights(weights)
```

Nonnegative weights are deliberate; arbitrary signed-sum normalization is a different algorithm.

### A.9. Library logger and application configuration

Library module:

```python
import logging

logger = logging.getLogger(__name__)


def report_sample_count(count: int) -> None:
    """Log the number of processed samples."""
    logger.info("processed %d samples", count)
```

Application entry point may call `logging.basicConfig(level=logging.INFO, stream=sys.stderr)` once with appropriate imports; respect host logging when integrated.

### A.10. Mutable defaults and external validation

```python
def append_item(item: str, items: list[str] | None = None) -> list[str]:
    """Append a nonempty item; mutate items when it is supplied."""
    if not item:
        raise ValueError("item must be nonempty")

    target = [] if items is None else items
    target.append(item)

    return target
```

### A.11. Complete multi-stage contract: checked bundle

```python
import hashlib
import json
from dataclasses import dataclass
from pathlib import Path

CURRENT_SCHEMA = 1


class BundleError(ValueError):
    """Invalid or unreadable bundle."""


@dataclass(frozen=True)
class Bundle:
    """Verified payload and schema version."""

    schema_version: int
    payload: bytes


def load_bundle(directory: Path) -> Bundle:
    """Read and verify a local bundle containing meta.json and payload.bin.

    Raises:
        FileNotFoundError: A required file is missing.
        BundleError: A file cannot be read, metadata is invalid, or integrity
            or schema validation fails.
    """
    meta_path = directory / "meta.json"
    data_path = directory / "payload.bin"

    try:
        metadata: object = json.loads(meta_path.read_text(encoding="utf-8"))
        payload = data_path.read_bytes()
    except FileNotFoundError:
        raise
    except (OSError, ValueError) as exc:
        raise BundleError(f"cannot read bundle {directory}") from exc

    if not isinstance(metadata, dict):
        raise BundleError("metadata must be a JSON object")

    schema: object = metadata.get("schema_version")
    expected_hash: object = metadata.get("payload_sha256")
    if not isinstance(schema, int) or isinstance(schema, bool) or schema != CURRENT_SCHEMA:
        raise BundleError("unsupported schema version")
    if not isinstance(expected_hash, str):
        raise BundleError("payload_sha256 must be a string")

    # Verify integrity before exposing payload bytes to the caller.
    actual_hash = hashlib.sha256(payload).hexdigest()
    if expected_hash != actual_hash:
        raise BundleError("payload hash mismatch")

    return Bundle(schema_version=CURRENT_SCHEMA, payload=payload)
```

Assumes a local bundle of trusted size; untrusted/large inputs need limits and a trust policy. A digest checks integrity against the manifest, not authenticity.

## Appendix B. Source review checklist

- [ ] Profile known; applicable checks/tests run or omissions reported.
- [ ] Names, paragraphs, comments and docstrings convey responsibility/contracts.
- [ ] Inputs, outputs, mutation, state, resource ownership, errors and trust boundaries explicit.
- [ ] Units, shapes, precision, tolerances, mode and gradient/state behavior correct where relevant.
- [ ] No unjustified suppressions, dead code, hidden effects, unnecessary abstractions or secret exposure.
- [ ] Behavior changes intentional and verified; style-only changes preserve behavior.

## References (informative)

- [PEP 8 — Style Guide for Python Code](https://peps.python.org/pep-0008/)
- [PEP 257 — Docstring Conventions](https://peps.python.org/pep-0257/)
- [PEP 484 — Type Hints](https://peps.python.org/pep-0484/)
- [PEP 698 — Override Decorator](https://peps.python.org/pep-0698/)
- [pytest assertions](https://docs.pytest.org/en/stable/how-to/assert.html)
- [Google Python Style Guide](https://google.github.io/styleguide/pyguide.html)
- [Ruff formatter](https://docs.astral.sh/ruff/formatter/) and [settings](https://docs.astral.sh/ruff/settings/)
- [mypy documentation](https://mypy.readthedocs.io/)
- [NumPy typing](https://numpy.org/doc/stable/reference/typing.html) and [testing](https://numpy.org/doc/stable/reference/testing.html)
- [PyTorch numerical accuracy](https://docs.pytorch.org/docs/stable/notes/numerical_accuracy.html)

Reference configurations and repository procedures live only in Project Style to prevent drift.
