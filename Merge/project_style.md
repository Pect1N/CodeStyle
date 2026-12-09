# Project Style (Python)

**Статус:** draft v1.1 (merge), 2026-12-09.  
**Основано на:** `../Rustam/project_style_v0.4.2_ru.md` (v0.4.2) + требования из `../Nikolay/codestyle_rus.md` (инструменты/waiver/CI) + практический профиль из `../Nikita/CODE_STYLE.md`.  
**Компаньон:** [`code_style.md`](code_style.md).

> **MUST / MUST NOT** — обязательно / запрещено; нарушение блокирует приёмку, если нет оформленного waiver (исключения).  
> **SHOULD / SHOULD NOT** — рекомендация по умолчанию; отклонение требует обоснования.  
> **MAY** — допустимый вариант по контексту.

---

## 0. Область

**PS-GEN-001 (MUST).** Project Style регулирует репозиторий: структуру, зависимости, окружение, инструменты, конфигурацию, тестовый контур, CI (Continuous Integration — непрерывная интеграция), данные/артефакты, безопасность поставки, документацию и релизы.  
**PS-GEN-002 (MUST).** Код внутри файлов регулируется [`code_style.md`](code_style.md).  
**PS-GEN-003 (MUST).** Новый проект соответствует MUST; существующий — не ухудшает соответствие и фиксирует техдолг.

---

## 1. Структура репозитория

**PS-REP-001 (MUST).** Минимальный набор для поддерживаемого проекта:

```text
project/
  pyproject.toml
  README.md
  CHANGELOG.md            # для библиотек/сервисов с релизами
  docs/
    exceptions.md         # реестр waiver
  src/<package_name>/
  tests/
  .gitignore
  .editorconfig          # SHOULD
  .gitattributes         # SHOULD
```

**PS-REP-002 (MUST).** Исходный код — в `src/`; тесты — в `tests/`; скрипты запуска/утилиты — в `scripts/` (если нужны).  
**PS-REP-003 (SHOULD).** Разделять слои: `domain/` (чистая логика) отделён от `io/`/`adapters/`/`cli/` (CLI — command-line interface).  
**PS-REP-004 (MUST).** Не хранить в git секреты, большие бинарники, локальные кеши, виртуальные окружения, сгенерированные артефакты (кроме намеренно версионируемых эталонов с обоснованием).  
**PS-REP-005 (MUST).** Имена пакетов/модулей — `snake_case`, без пробелов и нестабильных аббревиатур.  
**PS-REP-006 (SHOULD).** `.editorconfig` и `.gitattributes` согласованы с профилем проекта: UTF-8, LF для кода/текста, CRLF для BAT/CMD. Не нормализовать существующие окончания строк массово без отдельной задачи.

Рекомендуемая структура (вариант):

```text
src/<package_name>/
  __init__.py
  domain/
  io/
  cli.py
tests/
  unit/
  integration/
docs/
  decisions/
  exceptions.md
```

---

## 2. Зависимости и окружение

**PS-DEP-001 (MUST).** Единый источник метаданных и зависимостей — `pyproject.toml`.  
**PS-DEP-002 (MUST).** Зависимости фиксируются lock-файлом (предпочтительно `uv.lock`) для воспроизводимой установки.  
**PS-DEP-003 (MUST).** Разделять runtime и dev зависимости (`[project.optional-dependencies]` / groups: `dev`, `test`, `lint`, `docs` по принятой схеме).  
**PS-DEP-004 (SHOULD).** Минимизировать зависимости; новая зависимость требует обоснования (зачем, лицензия, размер/риски).  
**PS-DEP-005 (MUST).** Поддерживаемая версия Python фиксируется в `pyproject.toml` (`requires-python`) и в CI. Базовая рекомендация: `>=3.11`; проект MAY использовать 3.13 как выбранный профиль, но синтаксис и настройки `ruff.target-version`/`mypy.python_version` должны соответствовать минимальной поддерживаемой версии.  
**PS-DEP-006 (MUST).** Секреты и машинные параметры — через переменные окружения/секрет-хранилище, не в коде и не в git. Предоставлять `.env.example` без секретов.

---

## 3. Конфигурация инструментов

**PS-TOOL-001 (MUST).** Конфигурация `ruff`, `mypy`, `pytest`, coverage централизована в `pyproject.toml` (если инструмент поддерживает). `pyproject.toml` — источник фактически проверяемых требований; документы стандарта содержат и рекомендации, не проверяемые автоматически.  
**PS-TOOL-002 (MUST).** Единый набор команд проверки документирован в README (или `Makefile`/task runner).

Готовые шаблоны (вынесены из appendix Rustam Project Style и адаптированы под решения Merge): [`templates/.editorconfig`](templates/.editorconfig), [`templates/.gitattributes`](templates/.gitattributes), [`templates/.pre-commit-config.yaml`](templates/.pre-commit-config.yaml), [`templates/Makefile`](templates/Makefile), [`templates/.gitignore`](templates/.gitignore), [`templates/pyproject.snippet.toml`](templates/pyproject.snippet.toml).

Минимальный набор команд (пример):

```bash
uv sync
uv run ruff format --check .
uv run ruff check .
uv run mypy src
uv run pytest -q
git diff --check
```

Если проект не использует `uv`, те же команды запускаются через активированное окружение: `python -m pip install -U ruff mypy pytest pytest-cov`, затем `ruff format --check .`, `ruff check .`, `mypy src`, `pytest -q`.

**PS-TOOL-003 (SHOULD).** Pre-commit hooks включают минимум: ruff format, ruff check, базовые sanity-hooks (EOF (end-of-file) / whitespace / YAML (YAML Ain't Markup Language) / TOML (Tom's Obvious Minimal Language)).  
**PS-TOOL-004 (MUST).** Версии инструментов фиксируются (lock/dev-deps/pre-commit rev) для воспроизводимости.  
**PS-TOOL-005 (SHOULD).** Ruff-профиль может включать `C901` (`max-complexity = 25` или строже), `PLR0917` (`max-positional-args = 10`, если правило поддерживается), `ANN401`, `N812`, `S311`, `S603`, `PLW0603`. Исключения — точечные, с причиной; тесты — через `per-file-ignores` (например, `S101`, `ANN`, `D`, `S311`).  
**PS-TOOL-006 (MUST).** Не включать `--unsafe-fixes` автоматически; автоисправления и форматирование ограничивать изменёнными файлами/областью задачи.

Пример фрагмента `pyproject.toml` (полный минимальный шаблон — в [`templates/pyproject.snippet.toml`](templates/pyproject.snippet.toml)):

```toml
[project]
name = "package_name"
version = "0.1.0"
requires-python = ">=3.11"

[tool.ruff]
line-length = 88
target-version = "py311"

[tool.ruff.lint]
select = [
  "E", "F", "W", "I", "B", "UP", "N", "ANN",
  "S", "BLE", "TRY", "C4", "SIM", "RUF",
  "C901", "PLR0917", "PLW0603",
]

[tool.ruff.format]
quote-style = "double"

[tool.ruff.lint.mccabe]
max-complexity = 25

[tool.ruff.lint.pylint]
max-positional-args = 10

[tool.mypy]
python_version = "3.11"
strict = true
warn_unused_configs = true
files = ["src"]

[tool.pytest.ini_options]
testpaths = ["tests"]
addopts = "-q"

[tool.coverage.run]
source = ["src"]
branch = true
```

---

## 4. Тестирование и качество

**PS-QA-001 (MUST).** Тесты запускаются одной командой локально и в CI.  
**PS-QA-002 (MUST).** Для Production: unit + integration (по риску) обязательны; регрессия на баг обязательна.  
**PS-QA-003 (SHOULD).** Покрытие — информативная метрика; порог фиксируется командой и не снижается ради прохождения тестов. Рекомендуемый baseline для Production/Shared research — 75% общего покрытия строк и ветвей при включённом измерении; для Exploration допускается осознанно более низкий порог/waiver.  
**PS-QA-004 (MUST).** Тесты не требуют внешней недоступной инфраструктуры без явной маркировки (`integration`/`e2e`) и изоляции.  
**PS-QA-005 (SHOULD).** Для численных/ML (Machine Learning — машинное обучение) задач фиксировать эталонные датасеты/seed/допуски.  
**PS-QA-006 (SHOULD).** Для корректной области покрытия указывать `source` в `[tool.coverage.run]` и запускать `pytest --cov`. Для src-layout: `pytest --cov=src`; для flat-layout: `pytest --cov=<package>`. Обычный `pytest` покрытие не измеряет.

---

## 5. CI/CD

**PS-CI-001 (MUST).** CI (Continuous Integration — непрерывная интеграция) запускает проверки на PR (pull request — запрос на слияние) и на основной ветке.  
**PS-CI-002 (MUST).** Минимальные quality gates: format check, lint, type check (по профилю), tests.  
**PS-CI-003 (SHOULD).** Матрица Python-версий/ОС соответствует заявленной поддержке.  
**PS-CI-004 (MUST).** Секреты CI — только в секретах платформы; не печатать в логах.  
**PS-CI-005 (SHOULD).** Сборка артефактов (wheel/sdist/docker — по типу проекта) воспроизводима и проверяется в CI.

---

## 6. Данные, эксперименты и артефакты

**PS-DATA-001 (MUST).** Данные/датасеты не коммитить в git без необходимости; большие файлы — через DVC (Data Version Control) / LFS (Large File Storage) / объектное хранилище (по решению команды).  
**PS-DATA-002 (MUST).** Для воспроизводимого эксперимента фиксировать: версию кода (commit), конфиг, seed, версию данных, команду запуска, ключевые метрики.  
**PS-DATA-003 (SHOULD).** Структура артефактов эксперимента:

```text
artifacts/<experiment_id>/
  config.yaml
  metrics.json
  logs/
  plots/ (optional)
```

**PS-DATA-004 (MUST).** Ноутбуки — для исследования; production-логика выносится в `src/`. Ноутбуки очищать от тяжёлых выводов/секретов перед коммитом (SHOULD).

---

## 7. Логирование, наблюдаемость, ошибки

**PS-OBS-001 (MUST).** Конфигурация логирования выполняется в точке входа, не в библиотечных модулях.  
**PS-OBS-002 (SHOULD).** Логи структурируемы (ключевые поля: событие, id, параметры), без секретов/PII (Personally Identifiable Information — персональные данные).  
**PS-OBS-003 (MUST).** CLI/сервисы возвращают ненулевой код/корректный статус при ошибке; ошибки диагностируемы.

---

## 8. Документация

**PS-DOC-001 (MUST).** `README.md` содержит: назначение, требования, быстрый старт, команды проверки/запуска, структуру проекта.  
**PS-DOC-002 (SHOULD).** `CHANGELOG.md` ведётся для релизных проектов (Keep a Changelog/семвер — по договорённости).  
**PS-DOC-003 (MUST).** Архитектурные/ключевые решения фиксировать в `docs/decisions/` (ADR — Architecture Decision Record) при значимом влиянии.  
**PS-DOC-004 (MUST).** Публичный API (Application Programming Interface) / CLI документирован (docstring + README/ docs).

---

## 9. Безопасность поставки

**PS-SEC-001 (MUST).** Не коммитить секреты; использовать `.gitignore` и секрет-сканирование (при наличии).  
**PS-SEC-002 (SHOULD).** Регулярно обновлять зависимости; проверять уязвимости (`pip-audit`/эквивалент) в CI по политике команды.  
**PS-SEC-003 (MUST).** Сборка и релиз выполняются из чистого состояния (CI/tag), не «с локальной машины с правками».  

---

## 10. Релизы и версионирование

**PS-REL-001 (SHOULD).** Семантическое версионирование для библиотек/публичных API.  
**PS-REL-002 (MUST).** Релиз помечается тегом и имеет описание изменений.  
**PS-REL-003 (MUST).** Миграции/ломающие изменения документируются (migration notes).

---

## 11. Waiver и техдолг

**PS-WAI-001 (MUST).** Исключения из MUST правил фиксируются в `docs/exceptions.md` по шаблону [`waiver_template.md`](waiver_template.md).  
**PS-WAI-002 (MUST).** Каждый waiver имеет владельца, срок/дату пересмотра и критерий закрытия.  
**PS-WAI-003 (SHOULD).** Просроченные waiver пересматриваются на регулярной основе (напр., раз в спринт/месяц).

---

## 12. Минимальный чек-лист проекта

- [ ] `pyproject.toml` + lock-файл присутствуют.
- [ ] `ruff format/check`, `mypy` (по профилю), `pytest` проходят.
- [ ] При включённом coverage порог зафиксирован и не снижен.
- [ ] `git diff --check` проходит; `.editorconfig`/`.gitattributes` согласованы.
- [ ] README описывает запуск и проверки.
- [ ] Секреты не в репозитории, есть `.env.example`.
- [ ] CI запускает quality gates.
- [ ] `docs/exceptions.md` существует (может быть пустым шаблоном).
- [ ] Для экспериментов зафиксированы seed/конфиг/версия данных.
