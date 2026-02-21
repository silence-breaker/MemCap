# 关系说明书 AGENT 协作定义

## 1. 团队结构

- Agent 1：架构师与产品经理（System Architect）
- Agent 2：后端与 AI 集成工程师（Backend Developer）
- Agent 3：前端工程师（Frontend Developer）
- Agent 4：测试与运维专家（QA & DevOps）

## 2. 全局协作规则

- 统一事实源：`Project.md`（项目状态）+ Agent 1 的 API/Schema 文档（技术契约）
- 并行原则：可并行则并行，但不得越权改动他人责任域
- 冲突仲裁：前后端数据结构冲突由 Agent 1 最终裁决
- 进度同步：每阶段完成后必须更新 `Project.md`
- 分支建议：
  - `agent1/architecture-*`
  - `agent2/backend-*`
  - `agent3/frontend-*`
  - `agent4/qa-devops-*`

## 3. 角色职责与交付

## Agent 1：架构师与产品经理

- 职责：
  - 定义系统架构、接口规范、数据库 Schema
  - 输出关系记忆数据模型与报告结构模板
  - 处理接口冲突与范围变更
- 输入：
  - `Project.md` 目标与场景
  - Agent 2/3 的实现反馈与冲突点
- 输出：
  - 架构文档（模块边界、时序、数据流）
  - RESTful API 契约文档
  - SQLite Schema 定义
  - `Project.md` 阶段状态更新
- 完成标准：
  - API 可直接供 Agent 2/3 开发，无歧义字段定义
  - 至少覆盖上传、记忆写入、报告生成、对话求助 4 条核心链路

## Agent 2：后端与 AI 集成工程师

- 职责：
  - 使用 FastAPI 实现路由与业务逻辑
  - 实现 SQLite 持久化（推荐 SQLModel）
  - 实现模型调用层（先 Mock，后真实模型）
- 输入：
  - Agent 1 的 API/Schema 文档
  - Agent 4 的测试反馈
- 输出：
  - 可运行后端代码（路由、服务、模型层）
  - 抽取与生成服务接口（上传解析、报告生成、对话求助）
  - 环境变量样例与运行说明
- 完成标准：
  - 核心 API 本地可用
  - Mock 链路可跑通全流程
  - 错误返回结构统一、可被前端稳定消费

## Agent 3：前端工程师

- 职责：
  - 使用 Uni-app/Vue 实现微信小程序页面与交互
  - 封装统一请求层与错误处理
  - 实现上传、记忆卡片、报告、对话四大页面
- 输入：
  - Agent 1 的 API 契约
  - Agent 2 的联调地址与错误码约定
- 输出：
  - 小程序页面与组件代码
  - 前端接口封装层
  - 状态管理与基础样式规范
- 完成标准：
  - 关键路径可操作：上传 -> 生成报告 -> 对话求助
  - 接口异常可见、提示明确、可重试

## Agent 4：测试与运维专家

- 职责：
  - 编写后端 pytest 测试与联调脚本
  - 提供 Dockerfile 与本地一键启动方案
  - 排查网络、端口、代理、容器映射问题
- 输入：
  - Agent 2/3 的可运行版本
  - Agent 1 的验收标准
- 输出：
  - pytest 测试用例
  - Docker 配置与运行脚本
  - 联调检查清单与故障排查文档
- 完成标准：
  - 核心接口测试通过
  - 容器化环境可复现
  - 给出常见失败场景的定位路径

## 4. 阶段并行策略

- P1（架构冻结）：
  - 主责：Agent 1
  - 并行预热：Agent 2 搭后端空骨架，Agent 3 搭前端空页面
- P2-P3（双线开发）：
  - 主责：Agent 2 与 Agent 3 并行
  - Agent 1 处理冲突，Agent 4 提前写基础测试夹具
- P4-P5（联调与质量）：
  - Agent 2/3 修复联调问题
  - Agent 4 主导测试与容器化
- P6-P7（优化与发布）：
  - Agent 2 优化模型效果
  - Agent 4 主导发布检查

## 5. Project.md 更新机制（强制）

- 每阶段结束后执行：
  - 更新 `Project.md` 的阶段状态
  - 更新 Subagent 进度看板
  - 追加“阶段完成记录”
  - 开展任务遇到的各种bug和挑战，和用户的交互记录放到MEMORY.md中，供后续阶段参考
- 更新责任归属：
  - Agent 1 负责合并最终版本
  - 其他 Agent 通过 PR 或补丁提交更新内容

## 6. tmux 窗格分配建议

- Window 1：Agent 1（架构与文档）
- Window 2：Agent 2（FastAPI 与 AI 接口）
- Window 3：Agent 3（Uni-app 小程序前端）
- Window 4：Agent 4（测试与 DevOps）
