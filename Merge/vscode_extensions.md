# VS Code: расширения для работы с CodeStyle

Руководство по настройке VS Code под стандарты этого репозитория. Дополняет
[`code_style.md`](code_style.md) и [`project_style.md`](project_style.md): здесь
собраны расширения, которые обеспечивают автоматическое форматирование, линтинг,
проверку типов, тесты и работу с Markdown/TOML/YAML.

Список расширений синхронизирован с:

- [`templates/install-vscode-extensions.ps1`](templates/install-vscode-extensions.ps1) — автоматическая установка;
- [`templates/vscode.extensions.json`](templates/vscode.extensions.json) — рекомендации рабочего пространства.

## Быстрый старт

Из корня репозитория (Windows PowerShell 5.1+ или PowerShell 7+):

```powershell
# 1. Посмотреть, чего не хватает, без изменений в системе
powershell -NoProfile -ExecutionPolicy Bypass -File .\Merge\templates\install-vscode-extensions.ps1 -DryRun

# 2. Установить обязательные расширения
powershell -NoProfile -ExecutionPolicy Bypass -File .\Merge\templates\install-vscode-extensions.ps1

# 3. Установить обязательные и рекомендуемые
powershell -NoProfile -ExecutionPolicy Bypass -File .\Merge\templates\install-vscode-extensions.ps1 -IncludeOptional
```

Вместо PowerShell-команды можно дважды щёлкнуть
`Merge\templates\install-vscode-extensions.cmd` (обязательные расширения) или
запустить его из терминала с ключами `-IncludeOptional` / `-DryRun`.

Требования:

- VS Code установлен, команда `code` доступна в `PATH` (проверка: `code --version`);
- если `code` не найден — в VS Code выполнить `Shell Command: Install 'code' command in PATH`
  и перезапустить терминал.

Скрипт идемпотентен: уже установленные расширения пропускаются, в конце выполняется
повторная проверка и возвращается код `1`, если что-то не установилось.

## Обязательные расширения

| Расширение | ID | Назначение | Связь со стандартом |
|---|---|---|---|
| EditorConfig for VS Code | `EditorConfig.EditorConfig` | Применяет правила `.editorconfig` | `templates/.editorconfig`: отступы, кодировка, переводы строк |
| Even Better TOML | `tamasfe.even-better-toml` | Подсветка и валидация TOML | `pyproject.toml`, `templates/pyproject.snippet.toml` |
| YAML | `redhat.vscode-yaml` | Валидация YAML | `.pre-commit-config.yaml`, конфигурация CI |
| markdownlint | `DavidAnson.vscode-markdownlint` | Линтинг Markdown | Документы `Merge/`, `Nikolay/`, `Rustam/` |
| Ruff | `charliermarsh.ruff` | Форматирование и линтинг Python | CS-FMT-002, CS-FMT-003, CS-FMT-006, PS-TOOL-001 |
| Mypy | `matangover.mypy` | Проверка типов | CS-TYP-006 |
| Python | `ms-python.python` | Интерпретатор, окружения, тесты `pytest` | CS-TST-006, PS-TOOL-001 |
| Pylance | `ms-python.vscode-pylance` | Языковой сервер, типы, автодополнение | Аннотации типов, навигация по коду |

`pytest` отдельным расширением не нужен: тестирование встроено в актуальное
расширение `ms-python.python` (панель Testing).

## Рекомендуемые расширения

Ставятся с ключом `-IncludeOptional`; каждое можно установить и вручную.

| Расширение | ID | Назначение |
|---|---|---|
| Markdown All in One | `yzhang.markdown-all-in-one` | Оглавление, списки, таблицы, горячие клавиши |
| Code Spell Checker | `streetsidesoftware.code-spell-checker` | Проверка орфографии (английский) |
| Code Spell Checker Russian | `streetsidesoftware.code-spell-checker-russian` | Проверка орфографии (русский) |
| Coverage Gutters | `ryanluker.vscode-coverage-gutters` | Визуализация отчётов `pytest-cov` |
| Makefile Tools | `ms-vscode.makefile-tools` | Поддержка `templates/Makefile` |
| Error Lens | `usernamehw.errorlens` | Показ диагностики в строке кода |
| GitLens | `eamodio.gitlens` | История и авторство строк |

## Почему не Black, isort и flake8

По [решениям Merge](README.md#решения-по-расхождениям-зафиксировано-в-merge)
канонический инструмент — `ruff`: он закрывает форматирование, сортировку импортов
и линтинг. Расширения `ms-python.black-formatter`, `ms-python.isort` и
`ms-python.flake8` добавлены в `unwantedRecommendations`, чтобы не создавать
конфликтующих форматтеров и дублирующих диагностик.

## Ручная установка и проверка

```powershell
# установить одно расширение
code --install-extension charliermarsh.ruff

# проверить установленные расширения и версии
code --list-extensions --show-versions

# обновить все расширения
code --update-extensions

# удалить расширение
code --uninstall-extension ms-python.black-formatter
```

Установка из VSIX (если Marketplace недоступен):

```powershell
code --install-extension .\path\to\extension.vsix
```

## Рекомендации для рабочего пространства

Чтобы VS Code сам предлагал недостающие расширения при открытии проекта,
скопируйте шаблон в корень проекта:

```powershell
New-Item -ItemType Directory -Force .vscode | Out-Null
Copy-Item .\Merge\templates\vscode.extensions.json .\.vscode\extensions.json
```

Шаблон `.gitignore` игнорирует `.vscode/`. Если рекомендации должны храниться в
репозитории команды, добавьте исключение:

```gitignore
!.vscode/extensions.json
```

## Проверка после установки

1. Перезагрузить окно VS Code (`Developer: Reload Window`).
2. Открыть Python-файл: форматирование через `Format Document` должно выполняться Ruff.
3. Проверить панель Problems: диагностика Ruff и mypy отображается.
4. Открыть `.md`-файл: замечания markdownlint видны в Problems.
5. Открыть панель Testing: тесты `pytest` обнаружены.
6. Открыть `pyproject.toml` и `.pre-commit-config.yaml`: подсветка и валидация работают.

## Типичные проблемы

| Симптом | Решение |
|---|---|
| `code` не найден | `Shell Command: Install 'code' command in PATH`, перезапуск терминала |
| Расширение не устанавливается | Проверить прокси/доступ к Marketplace, повторить с `--verbose`, при блокировке — установить из VSIX |
| Ruff не форматирует | `Format Document With...` → Ruff; проверить, что нет конфликтующего форматтера |
| Mypy не показывает ошибки | Убедиться, что выбран интерпретатор проекта и установлен `mypy` в окружении |
| Изменения не видны после установки | `Developer: Reload Window` |
| Remote/WSL | Запустить скрипт внутри WSL/контейнера, чтобы расширения установились в удалённое окружение |
| Несколько профилей VS Code | Повторить установку с нужным профилем: `code --profile <name> --install-extension <id>` |

## Поддержание списка

При изменении набора расширений обновляйте три места:

1. таблицы в этом файле;
2. массивы `$RequiredExtensions` / `$OptionalExtensions` в `templates/install-vscode-extensions.ps1`;
3. `recommendations` в `templates/vscode.extensions.json`.

Скрипт — источник истины для автоматизации; `extensions.json` — для подсказок
VS Code при открытии рабочего пространства.
