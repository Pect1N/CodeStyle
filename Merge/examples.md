# Примеры (Code Style / Project Style)

Примеры показывают применение правил из [`code_style.md`](code_style.md) и [`project_style.md`](project_style.md). Расшифровки сокращений — в [`code_style.md`](code_style.md), раздел 15.

Формат: плохо / хорошо. Комментарии указывают на нарушаемые/соблюдаемые правила.

## CS-GEN-003 / CS-API-001 — читаемость и SRP (Single Responsibility Principle — принцип единственной ответственности)

Плохо:

```python
def proc(d, f, t):
    # делает всё сразу
    if f:
        d = [x for x in d if x > 0]
    r = 0
    for x in d:
        r += x * 0.01 if t else x
    return r
```

Хорошо:

```python
def filter_positive(values: list[float]) -> list[float]:
    """Return only positive values."""
    return [value for value in values if value > 0]


def sum_values(values: list[float], *, scale: float = 1.0) -> float:
    """Return scaled sum of values."""
    return sum(values) * scale
```

Почему: имена раскрывают намерение, функции разделены по ответственности, параметры явные.

## CS-FMT-006 / CS-IMP-002 — импорты и побочные эффекты

Плохо:

```python
from os import *
import requests

DATA = requests.get("https://example.com/data").json()  # побочный эффект при импорте
```

Хорошо:

```python
from __future__ import annotations

import json
from pathlib import Path

import requests


def load_data(url: str, timeout_s: float = 10.0) -> dict[str, object]:
    """Load JSON (JavaScript Object Notation) payload from URL (Uniform Resource Locator)."""
    response = requests.get(url, timeout=timeout_s)
    response.raise_for_status()
    payload = response.json()
    if not isinstance(payload, dict):
        raise ValueError("Expected JSON object")
    return payload
```

Почему: нет `import *`, нет сетевого вызова на уровне импорта, контракт явный.

## CS-API-003 — mutable default

Плохо:

```python
def add_item(item: str, bucket: list[str] = []) -> list[str]:
    bucket.append(item)
    return bucket
```

Хорошо:

```python
def add_item(item: str, bucket: list[str] | None = None) -> list[str]:
    """Append item to bucket and return it."""
    items = bucket if bucket is not None else []
    items.append(item)
    return items
```

## CS-API-004 — булевы флаги режима

Плохо:

```python
def load(path: str, as_text: bool, as_bytes: bool) -> object:
    ...
```

Хорошо:

```python
from pathlib import Path


def read_text(path: Path) -> str:
    """Read UTF-8 text file."""
    return path.read_text(encoding="utf-8")


def read_bytes(path: Path) -> bytes:
    """Read binary file."""
    return path.read_bytes()
```

## CS-TYP-001 / CS-ERR-003 — типы и диагностичные ошибки

Плохо:

```python
def parse_ratio(value):
    return int(value.split("/")[0]) / int(value.split("/")[1])
```

Хорошо:

```python
def parse_ratio(value: str) -> float:
    """Parse ratio in format 'a/b'."""
    try:
        left, right = value.split("/", maxsplit=1)
        numerator = float(left)
        denominator = float(right)
    except ValueError as err:
        raise ValueError(f"Invalid ratio format: {value!r}, expected 'a/b'") from err

    if denominator == 0:
        raise ValueError(f"Invalid ratio {value!r}: denominator must not be zero")
    return numerator / denominator
```

## CS-ERR-001 / CS-ERR-002 / CS-ERR-007 — обработка исключений

Плохо:

```python
try:
    do_work()
except:
    pass
```

Хорошо:

```python
import logging

logger = logging.getLogger(__name__)


class WorkError(RuntimeError):
    """Raised when background work fails."""


def run_work() -> None:
    """Run work and preserve diagnostic context."""
    try:
        do_work()
    except TimeoutError as err:
        logger.warning("work_timeout", extra={"operation": "do_work"})
        raise WorkError("Work timed out") from err
```

## CS-NUM-001 / CS-NUM-005 — численные сравнения и единицы

Плохо:

```python
if latency == 0.1:
    print("ok")
```

Хорошо:

```python
import math

LATENCY_TIMEOUT_MS = 100.0
LATENCY_TOLERANCE_MS = 0.5


def is_timeout(latency_ms: float) -> bool:
    """Return True when latency is within timeout tolerance."""
    return math.isclose(latency_ms, LATENCY_TIMEOUT_MS, abs_tol=LATENCY_TOLERANCE_MS)
```

## CS-NUM-003 — воспроизводимость ML (Machine Learning — машинное обучение)

Плохо:

```python
import random
import numpy as np

def make_split(data):
    random.shuffle(data)
    return data[:10], data[10:]
```

Хорошо:

```python
from __future__ import annotations

import numpy as np


def make_split(
    values: np.ndarray,
    *,
    seed: int,
    train_size: int,
) -> tuple[np.ndarray, np.ndarray]:
    """Split values deterministically."""
    if train_size < 0 or train_size > len(values):
        raise ValueError("train_size must be within [0, len(values)]")

    rng = np.random.default_rng(seed)
    indices = rng.permutation(len(values))
    train_idx = indices[:train_size]
    test_idx = indices[train_size:]
    return values[train_idx], values[test_idx]
```

## CS-DOC-001 / CS-DOC-005 — docstring и TODO

Плохо:

```python
def calc(a, b):
    # TODO: потом
    return a / b
```

Хорошо:

```python
def calculate_density(mass_kg: float, volume_m3: float) -> float:
    """Calculate material density.

    Args:
        mass_kg: Mass in kilograms.
        volume_m3: Volume in cubic meters.

    Returns:
        Density in kg/m^3.

    Raises:
        ValueError: If volume_m3 is zero.
    """
    # TODO(#245): replace with domain-specific validation rules.
    if volume_m3 == 0:
        raise ValueError("volume_m3 must not be zero")
    return mass_kg / volume_m3
```

## CS-API-009 / CS-FMT-013 — dataclass-конфигурация и вертикальный вызов

Плохо:

```python
def train(model, lr, wd, bs, seed, device, epochs):
    ...
```

Хорошо:

```python
from dataclasses import dataclass

import torch
from torch.optim import AdamW


@dataclass(frozen=True, slots=True)
class TrainingConfig:
    """Training parameters."""

    learning_rate: float
    weight_decay: float
    batch_size: int
    seed: int
    device: str
    epochs: int


def make_optimizer(model: torch.nn.Module, config: TrainingConfig) -> AdamW:
    """Create optimizer from the training config."""
    return AdamW(
        params=model.parameters(),
        lr=config.learning_rate,
        weight_decay=config.weight_decay,
    )
```

Почему: параметры образуют единое целое, сигнатура читается, вызов не превращается в длинную строку.

## CS-NAM-008 / CS-SEC-006 — точечные исключения Ruff

```python
import random
import subprocess
import sys

import torch.nn.functional as F  # noqa: N812

random.shuffle(image_paths)  # noqa: S311 — dataset experiment, not cryptography.

# S603: fixed argv from trusted config, reviewed.
subprocess.run([sys.executable, "train.py"], check=True)  # noqa: S603
```

Почему: исключение локальное и объяснено; глобально правила безопасности/имен не отключаются.

## CS-TST-007 / PS-QA-006 — покрытие

```bash
# src-layout: source = ["src"] в [tool.coverage.run]
pytest --cov=src

# flat-layout: заменить на реальное имя пакета
pytest --cov=package_name
```

Почему: обычный `pytest` покрытие не измеряет; `source` задаёт корректную область и переносимые пути.

## Шаблон waiver (исключение) — PS-WAI-001 / CS-GIT-004

```md
## WVR-20261207-legacy-config-any
- Статус: active
- Правило: CS-TYP-004
- Область: src/package_name/io/legacy_config.py:load_legacy
- Причина: сторонний формат возвращает неструктурированный JSON (JavaScript Object Notation) без схемы
- Риск: ошибки типов в рантайме
- Компенсация: валидация схемы на границе + unit-тесты на невалидные payload
- Владелец: @teamlead
- Дата создания: 2026-12-07
- Срок/дата пересмотра: 2027-01-15
- План удаления: перейти на TypedDict/Schema после миграции формата v2
- Ссылка: #123
```

## Мини-чеклист перед PR (pull request — запрос на слияние)

- [ ] PR (pull request — запрос на слияние) небольшой, цель понятна.
- [ ] Формат/линт/типы/тесты пройдены.
- [ ] Публичный API (Application Programming Interface) типизирован и документирован.
- [ ] Нет секретов/PII (Personally Identifiable Information — персональные данные; см. словарь в `code_style.md`, раздел 15) в коде/логах.
- [ ] Для численного/ML-кода указаны seed/shape/dtype/допуски.
- [ ] При нарушении MUST (обязательного правила) оформлен waiver (исключение).
