from afi.ingestion.contracts import FoodPriceSource


class SourceRegistry:
    """Explicit registry of configured provider adapters."""

    def __init__(self) -> None:
        self._sources: dict[str, FoodPriceSource] = {}

    def register(self, source: FoodPriceSource) -> None:
        code = source.source_code.strip().lower()
        if not code:
            raise ValueError("A source adapter must have a non-empty source_code.")
        if code in self._sources:
            raise ValueError(f"Source adapter already registered: {code}")
        self._sources[code] = source

    def get(self, source_code: str) -> FoodPriceSource:
        code = source_code.strip().lower()
        try:
            return self._sources[code]
        except KeyError as exc:
            raise KeyError(f"No source adapter registered for: {code}") from exc
