# Merge: единый Code Style (Python)

Эта папка содержит объединённый набор правил, собранный из трёх исходных наборов:

- `../Nikolay/codestyle_rus.md` (+ `../Nikolay/tables.md`) — правила с ID вида `PY-*`, примеры применения, чек-лист, шаблон waiver, матрица автопроверок.
- `../Rustam/codestyle_v0.4.2_ru.md` и `../Rustam/project_style_v0.4.2_ru.md` (v0.4.2, RU/EN) — нормативный Code Style / Project Style с уровнями MUST/SHOULD/MAY, профилями строгости и практиками для ML/DSP.
- `../Nikita/CODE_STYLE.md` — практический профиль: Python 3.13, строка 150, покрытие 75%, Ruff `C901`/`PLR0917`/`ANN401`/`N812`/`S311`/`S603`/`PLW0603`.

## Состав

- `code_style.md` — единый Code Style (правила написания кода).
- `project_style.md` — Project Style (репозиторий, зависимости, инструменты, CI (Continuous Integration — непрерывная интеграция), данные, документация, релизы).
- `review_checklist.md` — чек-лист ревью/PR (pull request — запрос на слияние).
- `waiver_template.md` — шаблон исключения (waiver — исключение).
- `examples.md` — примеры кода и шаблонов под выбранные правила.
- `vscode_extensions.md` — руководство по настройке VS Code: обязательные и рекомендуемые расширения, автоустановка, проверка.
- `templates/` — вынесенные шаблоны конфигурации (из appendix Rustam Project Style, адаптированы под решения Merge): `.editorconfig`, `.gitattributes`, `.pre-commit-config.yaml`, `Makefile`, `.gitignore`, `pyproject.snippet.toml`, `install-vscode-extensions.ps1` (+ `.cmd`), `vscode.extensions.json`.

Для Markdown в `Merge/.gitattributes` отключена проверка trailing whitespace: два пробела в конце строки используются как hard break.

## Сокращения

Расшифровки сокращений (API, CI, CLI, ML, DSP, PII, PR, ID, RAII и др.) см. в [`code_style.md`](code_style.md), раздел 15 «Словарь сокращений». В документах при первом уместном употреблении даётся inline-расшифровка.


## Термины

Определения ключевых терминов (MUST/SHOULD/MAY, контракт, профиль строгости, waiver, quality gate и др.) см. в [code_style.md](code_style.md), раздел 16 «Словарь терминов».

## Статус проекта

- Дата обновления статуса: `2026-12-09`.
- Репозиторий: `D:\Projects\CodeStyle` (GitHub: `Pect1N/CodeStyle`), ветка `main`, синхронизирован с `origin/main`.
- Состав репозитория: исходные материалы `Nikolay/`, `Rustam/`, `Nikita/`; объединённый набор `Merge/` (Code/Project Style, checklist, waiver, examples, templates, VS Code guide); правила для агентов `AGENTS.md` и `.opencode/skills/`.
- Базовый merge-профиль: `ruff format`, `line-length = 88`, Python `>=3.11` (floor), Google-style docstring по умолчанию, `TODO(#ID)`, `mypy strict` для Production/Shared research (по профилю). Профиль Nikita зафиксирован как вариация (150/3.13/75% и отдельные правила Ruff).

## Как применять

1. Для нового Python-проекта: принять оба документа как базу (`code_style.md` + `project_style.md`).
2. Для существующего проекта: применять правила к новому/изменяемому коду, фиксировать исключения через waiver.
3. По умолчанию профиль строгости — **Shared research**. Для production/библиотеки — **Production**. Для одноразового эксперимента — **Exploration** (с оговорками безопасности и воспроизводимости).
4. Отклонения от **MUST** оформляются по `waiver_template.md` (запись в `docs/exceptions.md`).
5. Инструментальные проверки настраиваются по `project_style.md` и запускаются локально/в CI (Continuous Integration — непрерывная интеграция).
6. Для профиля Nikita заменить `line-length`, `target-version`, `python_version` и включить `fail_under = 75` (см. комментарии в `templates/pyproject.snippet.toml`).

## Решения по расхождениям (зафиксировано в merge)

- База структуры: Rustam v0.4.2 (MUST/SHOULD/MAY, профили, разделение Code/Project Style).
- Практики из Nikolay включены как правила/приложения: ID правил `CS-*`/`PS-*`, чек-лист ревью, waiver, матрица автопроверок, словарь терминов.
- Практический профиль Nikita включён как набор значений для проектов, которым нужны Python 3.13, строка 150 и покрытие 75%.
- Форматирование: канонический форматер — `ruff format`; Black допускается только как осознанная альтернатива в проекте, но не вместе с конфликтующими правилами.
- Длина строки: 88 по умолчанию; проект MAY утвердить 100/120/150 в `pyproject.toml`/`.editorconfig`, но в одном репозитории — одно значение.
- Покрытие: рекомендуемый baseline 75% строк и ветвей для Production/Shared research; порог фиксирует команда, снижать его ради прохождения тестов нельзя.
- Python: floor `>=3.11`; 3.13 — проектный профиль; синтаксис и `target-version` соответствуют минимальной поддерживаемой версии.
- Docstring: Google-style по умолчанию; публичные модули/классы и нетривиальные функции обязательны, тривиальные однострочные MAY без docstring.
- Язык: идентификаторы, комментарии и docstrings — на английском; пользовательские строки, тестовые данные и документация MAY быть на русском.
- TODO/FIXME: только с идентификатором задачи (`TODO(#123): ...`).
- Типизация: для Production/Shared research — аннотации на публичных API обязательны, `mypy` в strict-режиме по возможности.
- Ruff: базовый набор + опционально `C901`/`PLR0917`/`PLW0603`; `ANN401`, `N812`, `S311`, `S603` — только точечные исключения с обоснованием.

## Открытые вопросы для команды

- Где хранить `docs/exceptions.md` и кто ответственный за waiver (в репозитории файла пока нет).
- Нужен ли дополнительный шаблон `AGENTS.md` для AI-агентов в целевых проектах (в этом репозитории базовый `AGENTS.md` уже есть).
- Нужен ли отдельный файл-профиль `templates/pyproject.nikita.toml` с 150/3.13/75% (сейчас используется вариант с комментариями в `templates/pyproject.snippet.toml`).
- Нужны ли EN-версии объединённых документов (`code_style.md` / `project_style.md`) или достаточно RU-версии.
