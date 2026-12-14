"""Minimal public FEWS NET market-price API client.

This module deliberately returns provider pages without mapping fields into
canonical observations. Field semantics and usage policy must be inspected
before normalization or publication.
"""

from __future__ import annotations

import json
from collections.abc import Iterator
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode, urlparse
from urllib.request import Request, urlopen


API_ROOT = "https://fdw.fews.net/api/"
MARKET_PRICE_ENDPOINT = "marketpricefacts/"


class FewsNetApiError(RuntimeError):
    """Raised when the FEWS NET API cannot return a usable response."""


class FewsNetMarketPriceClient:
    def __init__(self, timeout_seconds: int = 30) -> None:
        if timeout_seconds <= 0:
            raise ValueError("timeout_seconds must be greater than zero.")
        self.timeout_seconds = timeout_seconds

    def fetch_pages(
        self,
        country_code: str,
        start_date: str | None = None,
        end_date: str | None = None,
        page_size: int = 500,
    ) -> Iterator[dict]:
        country = country_code.strip().upper()
        if len(country) != 2 or not country.isalpha():
            raise ValueError("country_code must be a two-letter ISO country code.")
        if page_size < 1:
            raise ValueError("page_size must be greater than zero.")

        params: dict[str, str | int] = {
            "country_code": country,
            "fields": "simple",
            "format": "json",
            "page_size": page_size,
            "offset": 0,
        }
        if start_date:
            params["start_date"] = start_date
        if end_date:
            params["end_date"] = end_date

        next_url: str | None = (
            API_ROOT + MARKET_PRICE_ENDPOINT + "?" + urlencode(params)
        )

        visited_urls: set[str] = set()
        while next_url:
            if next_url in visited_urls:
                raise FewsNetApiError("API pagination returned a repeated URL.")
            visited_urls.add(next_url)
            parsed = urlparse(next_url)
            if parsed.scheme != "https" or parsed.netloc != "fdw.fews.net":
                raise FewsNetApiError("API pagination returned an untrusted URL.")

            request = Request(
                next_url,
                headers={"Accept": "application/json", "User-Agent": "AfricanFoodIntelligence/0.1"},
            )
            try:
                with urlopen(request, timeout=self.timeout_seconds) as response:
                    payload = json.loads(response.read().decode("utf-8"))
            except (HTTPError, URLError, TimeoutError, json.JSONDecodeError) as exc:
                raise FewsNetApiError(
                    f"FEWS NET market-price request failed: {exc}"
                ) from exc

            if not isinstance(payload, dict) or not isinstance(payload.get("results"), list):
                raise FewsNetApiError(
                    "Unexpected FEWS NET response: expected an object with a results list."
                )

            yield payload
            next_url = payload.get("next")
            if next_url is not None and not isinstance(next_url, str):
                raise FewsNetApiError("Unexpected pagination link type.")
