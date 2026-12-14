from abc import ABC, abstractmethod
from dataclasses import dataclass
from datetime import date, datetime
from typing import Any, Iterable


@dataclass(frozen=True)
class SourceRecord:
    source_record_id: str
    observation_date: date
    payload: dict[str, Any]
    retrieved_at: datetime


@dataclass(frozen=True)
class FetchRequest:
    country_iso3: str
    updated_after: datetime | None = None


class FoodPriceSource(ABC):
    """Boundary around an external food-price provider.

    Provider-specific HTTP, authentication, pagination and parsing belong
    inside concrete adapters, not in analytics or database code.
    """

    @property
    @abstractmethod
    def source_code(self) -> str:
        raise NotImplementedError

    @abstractmethod
    def fetch_records(self, request: FetchRequest) -> Iterable[SourceRecord]:
        raise NotImplementedError
