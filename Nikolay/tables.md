## Таблица PY-GEN-003

<table width="100%">
<tr>
<td width="50%">

```python
from typing import TypeAlias

# проверка pyright проходит, а mypy - нет
Json: TypeAlias = dict[str, "Json"] | list["Json"] | str | int | float | bool | None
```
</td>
<td width="50%">

```python
from typing import TypeAlias

# Общий вариант, понятный и mypy, и pyright (вместо спорной конструкции).
JsonScalar: TypeAlias = str | int | float | bool | None
Json: TypeAlias = JsonScalar | dict[str, "Json"] | list["Json"]
```

</td>
</tr>
</table>

## Таблица PY-FMT-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо:
billing.py на 1200 строк (HTTP + БД + парсинг)



```
</td>
<td width="50%">

```python
# Хорошо:
billing/
    api.py         # HTTP
    repository.py  # БД
    parsing.py     # парсинг/валидация
```

</td>
</tr>
</table>

## Таблица PY-FMT-002

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо:
result = report_service.calculate_report(user_id, start_date, end_date, include_archived=True, output_format="csv", timezone="Europe/Moscow")






```

</td>
<td width="50%">

```python
# Хорошо:
result = report_service.calculate_report(
    user_id,
    start_date,
    end_date,
    include_archived=True,
    output_format="csv",
    timezone="Europe/Moscow",
)
```

</td>
</tr>
</table>

## Таблица PY-FMT-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def a():
    return 1
def b():
    return 2
class C:
    def m1(self):
        return 1
    def m2(self):
        return 2





```
</td>
<td width="50%">

```python
# Хорошо
def a() -> int:
    return 1


def b() -> int:
    return 2


class C:
    def m1(self) -> int:
        return 1

    def m2(self) -> int:
        return 2
```

</td>
</tr>
</table>


## Таблица PY-FMT-010

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо. Две инструкции в одной строке
x = 1; y = 2
do_a(); do_b()

# Тоже плохо. Заголовок и тело блока в одной строке
if x > 0: print(x)
for item in items: process(item)

```
</td>
<td width="50%">

```python
# Хорошо
def build_report(
    user_id: int,
    *,
    include_archived: bool = False,
) -> Report:
    rows = load_rows(user_id)
    return Report.from_rows(rows, include_archived=include_archived)
```

</td>
</tr>
</table>


## Таблица PY-NAM-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо:
def f(a, b):
    return a * b
```
</td>
<td width="50%">

```python
# Хорошо
def calculate_area(width: float, height: float) -> float:
    return width * height
```

</td>
</tr>
</table>


## Таблица PY-NAM-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
from typing import TypeVar

type_t = TypeVar("type_t")



```
</td>
<td width="50%">

```python
# _co - только для "Выходных" значений (возвращаемое)
# _contra - только для "Входных" значений (аргументы)
from typing import TypeVar

T = TypeVar("T")
T_co = TypeVar("T_co", covariant=True)
T_contra = TypeVar("T_contra", contravariant=True)
```

</td>
</tr>
</table>


## Таблица PY-NAM-007

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
class User:
    def __init__(this, name):
        this.name = name

    @classmethod
    def from_guest(kls):
        return kls("guest")



```
</td>
<td width="50%">

```python
# Хорошо
class User:
    def __init__(self, name: str) -> None:
        self.name = name

    def greet(self) -> str:
        return f"Hi, {self.name}"

    @classmethod
    def from_guest(cls) -> "User":
        return cls("guest")
```

</td>
</tr>
</table>


## Таблица PY-MOD-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
# utils.py: HTTP, SQL, парсинг, форматирование, случайные хелперы.



```
</td>
<td width="50%">

```python
# Хорошо
# billing/invoices.py — только работа со счетами.
from myapp.billing.invoices import create_invoice

__all__ = ["create_invoice"]
```

</td>
</tr>
</table>


## Таблица PY-MOD-002

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
# myapp/services/billing.py
from ..config import DEFAULT_TIMEOUT_S
from ...utils import send_invoice
```
</td>
<td width="50%">

```python
# Хорошо
# myapp/services/billing.py
from myapp.config import DEFAULT_TIMEOUT_S
from myapp.services.notifications import send_invoice
```

</td>
</tr>
</table>

## Таблица PY-MOD-007

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
# script.py
print("Service started")  # выполняется при любом импорте



```
</td>
<td width="50%">

```python
# Хорошо
def main() -> None:
    print("Service started")

if __name__ == "__main__":
    main()
```

</td>
</tr>
</table>

## Таблица PY-TYP-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def calculate_total(prices):
    return sum(prices)
```
</td>
<td width="50%">

```python
# Хорошо
def calculate_total(prices: list[float]) -> float:
    return sum(prices)
```

</td>
</tr>
</table>

## Таблица PY-TYP-002

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def find_user_name(user_id: int) -> str:
    return None  # тип врёт
```
</td>
<td width="50%">

```python
# Хорошо
def find_user_name(user_id: int) -> str | None:
    return None
```

</td>
</tr>
</table>

## Таблица PY-TYP-004

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
from typing import Any

def parse(payload: Any) -> Any:
    return payload["id"]
```
</td>
<td width="50%">

```python
# Хорошо
from typing import Any

def parse_payload(payload: dict[str, Any]) -> int:
    return int(payload["id"])
```

</td>
</tr>
</table>

## Таблица PY-TYP-005

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def add_tag(tag: str, tags: list[str] = []) -> list[str]:
    tags.append(tag)
    return tags
```
</td>
<td width="50%">

```python
# Хорошо
from dataclasses import dataclass, field

@dataclass
class Article:
    title: str
    tags: list[str] = field(default_factory=list)
```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
# client.py
timeout = 10
# worker.py
timeout = 10  # магическое дублирование
```
</td>
<td width="50%">

```python
# Хорошо
# config.py
DEFAULT_TIMEOUT_S = 10

# client.py
from myapp.config import DEFAULT_TIMEOUT_S
```

</td>
</tr>
</table>

## Таблица PY-TYP-007

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def set_status(status: str) -> None:
    ...  # "new", "paid", "shipped"? любой текст?
```
</td>
<td width="50%">

```python
# Хорошо
from enum import Enum

class OrderStatus(str, Enum):
    NEW = "new"
    PAID = "paid"
    SHIPPED = "shipped"

def set_status(status: OrderStatus) -> None:
    ...
```

</td>
</tr>
</table>

## Таблица PY-TYP-008

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
class Point:
    def __init__(self, x, y):
        self.x = x
        self.y = y  # изменяемый shared-объект без необходимости
```
</td>
<td width="50%">

```python
# Хорошо
from dataclasses import dataclass

@dataclass(frozen=True, slots=True)
class Point:
    x: int
    y: int
```

</td>
</tr>
</table>

## Таблица PY-FUNC-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def process_user(user):
    validate(user)
    save_to_db(user)
    send_email(user)
    write_audit_log(user)
```
</td>
<td width="50%">

```python
# Хорошо
def validate_user(user: User) -> None: ...
def save_user(user: User) -> None: ...
def send_welcome_email(user: User) -> None: ...
```

</td>
</tr>
</table>

## Таблица PY-FUNC-002

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def fetch_users(limit, include_archived, with_deleted):
    ...

fetch_users(20, True, False)
```
</td>
<td width="50%">

```python
# Хорошо
def fetch_users(limit: int, *, include_archived: bool = False, with_deleted: bool = False) -> list[User]:
    ...

fetch_users(20, include_archived=True, with_deleted=False)
```

</td>
</tr>
</table>

## Таблица PY-FUNC-004

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def get_user(user_id: int):
    if user_id == 0:
        return False
    return {"id": user_id}
```
</td>
<td width="50%">

```python
# Хорошо
def get_user(user_id: int) -> dict[str, int] | None:
    if user_id == 0:
        return None
    return {"id": user_id}
```

</td>
</tr>
</table>

## Таблица PY-FUNC-005

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def process(order):
    if order:
        if order.is_paid:
            if order.items:
                ship(order)
```
</td>
<td width="50%">

```python
# Хорошо
def process(order: Order | None) -> None:
    if order is None:
        return
    if not order.is_paid:
        return
    if not order.items:
        return
    ship(order)
```

</td>
</tr>
</table>

## Таблица PY-FUNC-010

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
class Base: ...
class Base2(Base): ...
class SpecialBase(Base2): ...
class Concrete(SpecialBase): ...  # глубокая иерархия ради переиспользования
```
</td>
<td width="50%">

```python
# Хорошо
class EmailSender:
    def send(self, to: str, text: str) -> None:
        ...

class RegistrationService:
    def __init__(self, sender: EmailSender) -> None:
        self._sender = sender
```

</td>
</tr>
</table>

## Таблица PY-DOC-001

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
def load_users(path: Path):
    # публичная функция без docstring/контракта
    ...
```
</td>
<td width="50%">

```python
# Хорошо
def load_users(path: Path) -> list[User]:
    """Загружает пользователей из JSON-файла.

    Raises:
        FileNotFoundError: если файл не найден.
    """
    ...
```

</td>
</tr>
</table>

## Таблица PY-TOOL-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
API_KEY = "sk_live_123456"
```
</td>
<td width="50%">

```python
# Хорошо
import os

api_key = os.environ["MYAPP_API_KEY"]
```

</td>
</tr>
</table>

## Таблица PY-QA-003

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо
# "Тут legacy, не трогаем" — без scope, причины, срока и владельца.
```
</td>
<td width="50%">

```python
# Хорошо
Waiver: PY-FMT-001
Scope: src/legacy/parser.py (временно)
Reason: legacy-модуль будет разделён в задаче #456
Risk: сложнее ревью
Evidence: тесты проходят, поведение не меняется
Owner: @ivan
Approver: @lead
Expires: 2026-12-31
```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>

## Таблица PY-TYP-006

<table width="100%">
<tr>
<td width="50%">

```python
# Плохо

```
</td>
<td width="50%">

```python
# Хорошо

```

</td>
</tr>
</table>