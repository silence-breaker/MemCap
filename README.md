# MemCap

## QA/DevOps 基线（Agent4）

当前仓库已建立最小可运行的后端、测试与容器化基线，供 Agent2/Agent3 后续联调扩展。

### 基线内容

- `app/main.py`：最小 FastAPI 服务，提供 `GET /health`
- `tests/test_health.py`：健康检查冒烟测试
- `pytest.ini`：pytest 统一配置
- `Dockerfile`：后端运行镜像
- `docker-compose.yml`：本地一键启动配置

### 本地运行

```bash
python3 -m venv .venv
source .venv/bin/activate
pip3 install -r requirements-dev.txt
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

健康检查：

```bash
curl http://127.0.0.1:8000/health
```

### 运行测试

```bash
pytest
```

或使用脚本：

```bash
scripts/qa/run_pytest.sh
```

运行契约测试（对接 Agent2 后端后启用）：

```bash
MEMCAP_ENABLE_CONTRACT_TESTS=1 MEMCAP_API_BASE_URL=http://127.0.0.1:8000 pytest -m contract
```

说明：

- 契约测试默认关闭，不影响当前基线通过率
- 契约测试会检查 OpenAPI 是否覆盖核心接口：上传、记忆写入、送礼报告、关系总结、对话求助

脚本方式：

```bash
MEMCAP_API_BASE_URL=http://127.0.0.1:8000 scripts/qa/run_contract_tests.sh
```

### Docker 运行

```bash
docker build -t memcap-api:baseline .
docker run --rm -p 8000:8000 memcap-api:baseline
```

### Docker Compose 运行

```bash
docker compose up --build
```

一键 Docker 冒烟：

```bash
scripts/qa/docker_smoke.sh
```

### QA 文档

- 联调检查清单：`docs/qa/integration-checklist.md`
- 网络与容器排障：`docs/qa/network-troubleshooting.md`
