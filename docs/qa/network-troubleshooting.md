# 网络与容器排障清单（Agent4）

## 1. 依赖安装失败（pip 超时/代理错误）

- 检查基础网络：

```bash
curl -I https://pypi.org
```

- 如需代理，先确认环境变量：

```bash
echo "$HTTP_PROXY"
echo "$HTTPS_PROXY"
```

- 使用国内镜像（临时）：

```bash
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple -r requirements-dev.txt
```

## 2. Docker 不可用或无法连接

- 检查 Docker 服务：

```bash
docker --version
docker info
```

- WSL 环境下检查 Docker Desktop 集成是否开启
- 权限问题可先执行：

```bash
docker ps
```

若报 permission denied，确认用户已加入 `docker` 用户组并重新登录

## 3. 容器启动后健康检查不通过

- 查看容器状态与日志：

```bash
docker compose ps
docker compose logs --no-color --tail=200 api
```

- 检查端口占用：

```bash
ss -ltnp | grep 8000 || true
```

- 在容器内检查服务：

```bash
docker exec -it memcap-api python -c "import urllib.request; print(urllib.request.urlopen('http://127.0.0.1:8000/health').read())"
```

## 4. 契约测试失败定位

- 先确认后端 OpenAPI 正常：

```bash
curl http://127.0.0.1:8000/openapi.json | jq '.paths | keys'
```

- 核对缺失路径是否已在 Agent1 文档定版
- 与 Agent2 对齐失败项时，必须附上：
  - 失败的接口路径/方法
  - 实际 `openapi.json` 片段
  - 期望路径/方法（来自契约测试与项目文档）
