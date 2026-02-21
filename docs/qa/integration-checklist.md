# 联调检查清单（Agent4）

## 1. 启动前准备

- 确认 Python 版本：`python3 --version`（建议 3.10+）
- 确认 Docker/Compose 可用：`docker --version && docker compose version`
- 安装依赖：

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-dev.txt
```

## 2. 后端本地连通（Agent2 对接）

- 启动后端服务：

```bash
uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
```

- 健康检查：

```bash
curl http://127.0.0.1:8000/health
```

- OpenAPI 检查：

```bash
curl http://127.0.0.1:8000/openapi.json | head
```

## 3. pytest 检查

- 执行冒烟测试：

```bash
scripts/qa/run_pytest.sh
```

- 执行契约测试（需 Agent2 已实现核心接口）：

```bash
MEMCAP_API_BASE_URL=http://127.0.0.1:8000 scripts/qa/run_contract_tests.sh
```

## 4. 容器化检查

- 一键冒烟：

```bash
scripts/qa/docker_smoke.sh
```

- 手动流程：

```bash
docker compose up -d --build
curl http://127.0.0.1:8000/health
docker compose down
```

## 5. 关键对齐项（同步 Agent1/2/3）

- Agent1 需确认核心路径与方法：
  - `POST /api/v1/upload`
  - `POST /api/v1/memories`
  - `POST /api/v1/reports/gift`
  - `POST /api/v1/reports/summary`
  - `POST /api/v1/chat/assist`
- Agent2 接口落地后，需保证以上路径出现在 `openapi.json`
- Agent3 联调时优先调用健康检查与已实现接口，并反馈具体错误码与响应体
