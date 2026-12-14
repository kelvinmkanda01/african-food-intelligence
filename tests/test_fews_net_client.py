from unittest.mock import patch

import pytest

from afi.ingestion.fews_net import FewsNetApiError, FewsNetMarketPriceClient


def test_rejects_invalid_country_code():
    with pytest.raises(ValueError, match="two-letter ISO"):
        list(FewsNetMarketPriceClient().fetch_pages("Malawi"))


def test_rejects_invalid_page_size():
    with pytest.raises(ValueError, match="page_size"):
        list(FewsNetMarketPriceClient().fetch_pages("MW", page_size=0))


def test_rejects_untrusted_pagination_url():
    client = FewsNetMarketPriceClient()
    with patch("afi.ingestion.fews_net.urlopen") as mocked:
        mocked.return_value.__enter__.return_value.read.return_value = (
            b'{"count": 1, "next": "https://example.com/steal", "results": []}'
        )
        pages = client.fetch_pages("MW", page_size=10)
        next(pages)
        with pytest.raises(FewsNetApiError, match="untrusted URL"):
            next(pages)
