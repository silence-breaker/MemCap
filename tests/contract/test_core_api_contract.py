import os
from typing import Any

import httpx
import pytest

REQUIRED_ENDPOINTS = (
    ("post", "/api/v1/upload"),
    ("post", "/api/v1/memories"),
    ("post", "/api/v1/reports/gift"),
    ("post", "/api/v1/reports/summary"),
    ("post", "/api/v1/chat/assist"),
)


def _is_contract_test_enabled() -> bool:
    return os.getenv("MEMCAP_ENABLE_CONTRACT_TESTS", "0") == "1"


@pytest.fixture(scope="session")
def api_base_url() -> str:
    if not _is_contract_test_enabled():
        pytest.skip("契约测试默认关闭；设置 MEMCAP_ENABLE_CONTRACT_TESTS=1 后执行。")

    base_url = os.getenv("MEMCAP_API_BASE_URL", "").strip().rstrip("/")
    if not base_url:
        pytest.skip("请设置 MEMCAP_API_BASE_URL，例如 http://127.0.0.1:8000。")

    return base_url


@pytest.fixture(scope="session")
def openapi_doc(api_base_url: str) -> dict[str, Any]:
    with httpx.Client(timeout=10.0) as client:
        response = client.get(f"{api_base_url}/openapi.json")

    assert response.status_code == 200, "OpenAPI 文档不可用，请确认后端已启动。"
    return response.json()


@pytest.mark.contract
def test_core_paths_declared_in_openapi(openapi_doc: dict[str, Any]) -> None:
    paths: dict[str, Any] = openapi_doc.get("paths", {})
    missing: list[str] = []

    for method, path in REQUIRED_ENDPOINTS:
        operation = paths.get(path, {})
        if method not in operation:
            missing.append(f"{method.upper()} {path}")

    assert not missing, f"缺少核心业务接口声明: {', '.join(missing)}"


@pytest.mark.contract
def test_core_paths_define_error_responses(openapi_doc: dict[str, Any]) -> None:
    paths: dict[str, Any] = openapi_doc.get("paths", {})
    invalid: list[str] = []

    for method, path in REQUIRED_ENDPOINTS:
        operation = paths.get(path, {}).get(method, {})
        responses: dict[str, Any] = operation.get("responses", {})
        has_error_response = any(code.startswith("4") or code == "default" for code in responses)
        if not has_error_response:
            invalid.append(f"{method.upper()} {path}")

    assert not invalid, f"以下接口未定义 4xx/default 错误响应: {', '.join(invalid)}"
