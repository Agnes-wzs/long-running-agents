# 使用方法

这套模板用于启动一个新的 AI 辅助开发项目，并可在 **不修改现有 `CLAUDE.md`** 的前提下，结合 **Ralph Loop** 做自动循环推进。

## 一、核心分工

建议把这套模板理解为 4 层：

- `CLAUDE.md`：项目规则与执行流程
- `template.config.json`：项目目录、命令、测试配置
- `task.json`：任务列表与完成状态
- Ralph Loop：让 Claude 按同一目标持续多轮执行，直到完成或阻塞

也就是说：

- **不要改 `CLAUDE.md`**
- **用 Ralph Loop 做“自动续跑”**
- **用 `task.json` 做任务源**
- **用 `progress.txt` 做执行记录**

---

## 二、开始前先准备什么

在开始前，先填写这 3 个文件：

1. `template.config.json`
2. `architecture.md`
3. `task.json`

---

## 三、这 3 个文件分别做什么

### 1. `template.config.json`

用于配置项目的运行方式。

常见需要填写的字段：

- `projectName`：项目名称
- `projectDir`：实际代码目录，默认是 `app`
- `projectType`：项目类型，例如 `web-app`、`api-service`、`cli-tool`
- `installCommand`：安装依赖命令
- `devCommand`：开发启动命令
- `buildCommand`：构建命令
- `lintCommand`：静态检查命令
- `testCommand`：测试命令
- `startDevServer`：是否启动开发服务
- `devServerUrl`：本地访问地址
- `requiresBrowserTesting`：是否需要浏览器测试

示例：

```json
{
  "projectName": "my-next-app",
  "projectDir": "app",
  "projectType": "web-app",
  "packageManager": "npm",
  "installCommand": "npm install",
  "devCommand": "npm run dev",
  "buildCommand": "npm run build",
  "lintCommand": "npm run lint",
  "testCommand": "npm test",
  "startDevServer": true,
  "devServerUrl": "http://localhost:3000",
  "requiresBrowserTesting": true,
  "logDir": "automation-logs"
}
```

### 2. `architecture.md`

用于写清楚项目需求和架构。

建议至少写明：

- 项目目标
- 核心功能
- 技术栈
- 模块划分
- 数据模型
- API 或交互流程
- 验证标准
- 外部依赖与环境变量

### 3. `task.json`

用于拆分任务。

AI 会每次选择一个 `passes: false` 的任务去完成。

建议每个任务：

- 范围清晰
- 步骤具体
- 能独立验证
- 尽量能独立提交

---

## 四、标准使用方式

### 方式一：手动运行 Claude Code（推荐）

先进入模板目录：

```bash
cd /e/Test/generic-starter-template
```

然后启动 Claude Code，并输入下面这段提示词：

```text
请严格按照仓库中的 CLAUDE.md 工作：
1. 读取 template.config.json
2. 运行 ./init.sh
3. 读取 task.json
4. 选择一个 passes: false 的最高优先级任务
5. 只处理这一个任务
6. 完成实现并按配置验证
7. 更新 progress.txt
8. 验证通过后再将该任务标记完成
9. 如需要，按规则提交本次任务
如果阻塞，请停止并明确说明原因
```

适合场景：

- 第一次跑模板
- 需要人工随时审查
- 任务拆分还在调整中

---

## 五、怎么结合 Ralph Loop

Ralph Loop 适合做 **自动循环执行层**，但不要替代 `CLAUDE.md`。

### 推荐原则

1. 保持现有 `CLAUDE.md` 不变
2. Ralph Loop 只负责多轮推进
3. 完成条件必须服从项目验收规则
4. 一次只处理一个任务，不要并行改多个任务

### 推荐提示词

可以把 Ralph Loop 的目标写成：

```text
严格遵守仓库中的 CLAUDE.md：
- 先读取 template.config.json
- 再运行 ./init.sh
- 从 task.json 中选择一个 passes=false 的最高优先级任务
- 一次只处理这一个任务
- 在 projectDir 中完成实现
- 只运行 template.config.json 中定义的验证命令
- 验证通过后更新 progress.txt
- 只有在验证通过后才能把该任务的 passes 改为 true
- 如果项目已配置版本控制，则按 CLAUDE.md 规则提交
- 如果遇到阻塞，停止并明确说明原因，不要伪造完成
完成后输出：TASK_COMPLETE
```

### Ralph Loop 示例

```bash
/ralph-loop "严格遵守仓库中的 CLAUDE.md：先读取 template.config.json，再运行 ./init.sh，然后从 task.json 中选择一个 passes=false 的最高优先级任务，一次只处理这一个任务。实现后按配置验证，验证通过后更新 progress.txt，并将该任务标记完成；若阻塞则停止并说明原因。完成后输出 TASK_COMPLETE。" --max-iterations 8 --completion-promise "TASK_COMPLETE"
```

### 为什么这样结合

因为这套模板已经把规则写在 `CLAUDE.md` 里：

- 先读配置
- 再初始化
- 再选任务
- 验证通过前不能标记完成
- 阻塞时必须停

Ralph Loop 的价值，是让 Claude **没做完就继续下一轮**，而不是改写这些规则。

---

## 六、Ralph Loop 使用注意事项

### 1. 不要只靠口令判断完成

`TASK_COMPLETE` 只是循环停止信号，不等于任务真的完成。

真正完成应至少满足：

- 代码或文档改动已完成
- 必要验证已通过
- `progress.txt` 已记录
- `task.json` 已更新为通过（如果该任务确实完成）
- 如项目要求提交，则已完成提交准备

### 2. 不要绕过 `CLAUDE.md`

如果 Ralph Loop 的 prompt 与 `CLAUDE.md` 冲突，以 `CLAUDE.md` 为准。

### 3. 不要一次跑多个任务

这套模板明确要求一轮只完成一个任务点，便于验证和提交。

### 4. 被阻塞时要停

如果缺少：

- 环境变量
- 外部账号
- OAuth / 支付 / 人工审批
- 无法自动完成的验证条件

应停止并说明原因，不要继续硬跑。

---

## 七、自动运行方式

### 1. 跳过权限确认

```bash
claude -p --dangerously-skip-permissions
```

适合你已经确认模板流程没问题之后使用。

### 2. 使用 Ralph Loop 做循环推进

先确认：

- `template.config.json` 已填写
- `task.json` 已拆好任务
- `CLAUDE.md` 已符合你的项目规范
- 版本控制已准备好

再运行 Ralph Loop。

### 3. 使用脚本循环

```bash
./run-automation.sh 10
```

表示连续运行 10 轮，每轮处理一个任务。

建议先手动运行 1~2 轮，确认：

- 配置正确
- 任务拆分合理
- 初始化和测试命令可用
- Ralph Loop 的完成条件写得足够严格

再考虑自动化运行。

---

## 八、推荐使用顺序

1. 填写 `template.config.json`
2. 填写 `architecture.md`
3. 重写 `task.json`
4. 手动让 Claude Code 执行第一轮任务
5. 确认 `CLAUDE.md` 流程适合当前项目
6. 再接入 Ralph Loop 做自动续跑
7. 持续检查 `progress.txt`、验证结果和任务状态

---

## 九、适合 Ralph Loop 的场景

适合：

- 已经有明确任务列表
- 验证命令已配置好
- 需要连续推进多个独立任务
- 希望减少每轮人工输入

不太适合：

- 需求还很模糊
- 任务还没拆清楚
- 依赖大量人工决策
- 外部系统权限不完整

---

## 十、如果你不想自己填

也可以直接把这些信息告诉 Claude：

- 项目类型
- 技术栈
- 核心功能
- 是否需要浏览器测试
- 是否计划结合 Ralph Loop

然后让 Claude 帮你生成：

- `template.config.json`
- `architecture.md`
- `task.json`
- 适合本项目的 Ralph Loop 提示词

这样你就可以直接开始使用模板。