# Merge: единый Code Style (Python)

Эта папка содержит объединённый набор правил, собранный из двух исходных наборов:

- `../Nikolay/codestyle_rus.md` (+ `../Nikolay/tables.md`) — правила с ID вида `PY-*`, примеры применения, чек-лист, шаблон waiver, матрица автопроверок.
- `../Rustam/codestyle_v0.4.2_ru.md` и `../Rustam/project_style_v0.4.2_ru.md` (v0.4.2, RU/EN) — нормативный Code Style / Project Style с уровнями MUST/SHOULD/MAY, профилями строгости и практиками для ML/DSP.

## Состав

- `code_style.md` — единый Code Style (правила написания кода).
- `project_style.md` — Project Style (репозиторий, зависимости, инструменты, CI (Continuous Integration — непрерывная интеграция), данные, документация, релизы).
- `review_checklist.md` — чек-лист ревью/PR (pull request — запрос на слияние).
- `waiver_template.md` — шаблон исключения (waiver — исключение).
- `examples.md` — примеры кода и шаблонов под выбранные правила.
- `vscode_extensions.md` — руководство по настройке VS Code: обязательные и рекомендуемые расширения, автоустановка, проверка.
- `templates/` — вынесенные шаблоны конфигурации (из appendix Rustam Project Style, адаптированы под решения Merge): `.editorconfig`, `.pre-commit-config.yaml`, `Makefile`, `.gitignore`, `pyproject.snippet.toml`, `install-vscode-extensions.ps1` (+ `.cmd`), `vscode.extensions.json`.

## Сокращения

Расшифровки сокращений (API, CI, CLI, ML, DSP, PII, PR, ID, RAII и др.) см. в [`code_style.md`](code_style.md), раздел 15 «Словарь сокращений». В документах при первом уместном употреблении даётся inline-расшифровка.


## Термины

Определения ключевых терминов (MUST/SHOULD/MAY, контракт, профиль строгости, waiver, quality gate и др.) см. в [code_style.md](code_style.md), раздел 16 «Словарь терминов».

## Как применять

1. Для нового Python-проекта: принять оба документа как базу (`code_style.md` + `project_style.md`).
2. Для существующего проекта: применять правила к новому/изменяемому коду, фиксировать исключения через waiver.
3. По умолчанию профиль строгости — **Shared research**. Для production/библиотеки — **Production**. Для одноразового эксперимента — **Exploration** (с оговорками безопасности и воспроизводимости).
4. Отклонения от **MUST** оформляются по `waiver_template.md` (запись в `docs/exceptions.md`).
5. Инструментальные проверки настраиваются по `project_style.md` и запускаются локально/в CI (Continuous Integration — непрерывная интеграция).

## Решения по расхождениям (зафиксировано в merge)

- База структуры: Rustam v0.4.2 (MUST/SHOULD/MAY, профили, разделение Code/Project Style).
- Практики из Nikolay включены как правила/приложения: ID правил `CS-*`/`PS-*`, чек-лист ревью, waiver, матрица автопроверок, словарь терминов.
- Форматирование: канонический форматер — `ruff format`; Black допускается только как осознанная альтернатива в проекте, но не вместе с конфликтующими правилами.
- Длина строки: 88 символов по умолчанию (ruff), переносы/исключения — по инструменту.
- Docstring: Google-style по умолчанию (NumPy-style допустим как единый выбор команды).
- TODO/FIXME: только с идентификатором задачи (`TODO(#123): ...`).
- Типизация: для Production/Shared research — аннотации на публичных API обязательны, `mypy` в strict-режиме по возможности.

## Открытые вопросы для команды (нужно утвердить)

- Базовая версия Python (рекомендация: 3.11+) и поддерживаемые ОС.
- Политика по `black` (оставить только `ruff` или разрешить black как форматер).
- Порог покрытия и обязательные quality gates в CI (Continuous Integration — непрерывная интеграция).
- Стандарт docstring для команды: Google или NumPy.
- Где хранить `docs/exceptions.md` и кто утверждает waiver.