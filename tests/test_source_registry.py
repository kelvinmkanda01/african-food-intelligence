from unittest.mock import Mock

import pytest

from afi.ingestion.registry import SourceRegistry


def make_source(code: str):
    source = Mock()
    source.source_code = code
    return source


def test_registry_normalizes_source_code():
    registry = SourceRegistry()
    source = make_source("FEWS_NET")
    registry.register(source)
    assert registry.get("fews_net") is source


def test_registry_rejects_duplicate_source():
    registry = SourceRegistry()
    registry.register(make_source("fews_net"))
    with pytest.raises(ValueError, match="already registered"):
        registry.register(make_source("FEWS_NET"))


def test_registry_rejects_blank_source_code():
    registry = SourceRegistry()
    with pytest.raises(ValueError, match="non-empty"):
        registry.register(make_source("  "))
