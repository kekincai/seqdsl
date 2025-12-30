# 📐 Mermaid Sequence Diagram 扩展方案  
## —— 基于 DSL 的预处理器设计（生成 Mermaid）

---

## 1. 背景与目标

### 1.1 背景问题

Mermaid 的 `sequenceDiagram` 在工程实践中存在明显限制：

- ❌ 缺乏**复用机制**（无法定义/调用片段）
- ❌ 缺乏**参数化能力**（模板能力弱）
- ❌ 批量生成能力差（循环只能手写）
- ❌ 条件逻辑仅用于展示，不能用于“生成不同版本”
- ❌ 无静态检查（拼写错误、未声明 participant 不报错）
- ❌ 图规模变大后维护成本极高

---

### 1.2 方案目标

设计一套 **Mermaid 上层 DSL（领域特定语言）**，用于描述序列图逻辑，再 **转译生成标准 Mermaid `sequenceDiagram`**。

核心目标：

- ✅ **不修改 Mermaid 本体**
- ✅ 显著提升 **可维护性、抽象能力、工程体验**
- ✅ 与现有 Mermaid 渲染工具 **100% 兼容**
- ✅ 支持“像写代码一样画图”

---

## 2. 总体设计思路

### 2.1 架构总览

```text
┌─────────────┐
│  SeqDSL 文本 │   ← 人编写
└──────┬──────┘
       ↓
┌──────────────────┐
│ Parser / AST     │
└──────┬───────────┘
       ↓
┌──────────────────┐
│ Expander         │  ← def / call / for / if / include
└──────┬───────────┘
       ↓
┌──────────────────┐
│ Validator        │  ← 静态检查
└──────┬───────────┘
       ↓
┌──────────────────┐
│ Mermaid Emitter  │
└──────┬───────────┘
       ↓
┌──────────────────┐
│ .mmd 文件        │ → Mermaid CLI / VSCode / GitHub
└──────────────────┘
```

---

## 3. DSL 设计原则

1. **Mermaid 友好**  
   DSL 语义与 Mermaid sequence 一一映射，不引入“魔法行为”

2. **工程可维护**  
   强制结构化语法，避免纯字符串拼接

3. **弱侵入**  
   使用者无需了解 Racket / AST / 编译器原理

4. **文本优先**  
   DSL 文件清晰、可读、可 diff、适合代码评审

---

## 4. DSL 核心语法设计

### 4.1 文件结构示例

```text
diagram "Login Flow"

participants:
  web as "Web"
  api as "API"
  db  as "Database"

web -> api: POST /login(user)
api -> db: findUser(user)
db --> api: row
api --> web: 200 OK
```

---

### 4.2 Participant 定义规则

```text
participants:
  id [as "Display Name"]
```

- `id`：内部唯一标识（区分大小写）
- `Display Name`：Mermaid `as` 别名（可选）
- 可启用 `autoParticipants: true` 自动从消息中推断

---

### 4.3 消息语法

```text
from -> to: message
from --> to: response
from ->> to: async
from -->> to: async response
```

Mermaid 映射关系：

| DSL | Mermaid |
|----|--------|
| `->`  | `->>` |
| `-->` | `-->>` |
| `->>` | `->>` |
| `-->>` | `-->>` |

---

### 4.4 片段复用（核心能力）

#### 定义片段

```text
def auth_flow(user):
  web -> api: POST /login({user})
  api -> db: findUser({user})
```

#### 调用片段

```text
call auth_flow("paul")
```

规则说明：

- 使用 `{param}` 进行参数替换
- 参数数量必须严格匹配
- 支持嵌套调用
- 生成期展开（不是 Mermaid runtime）

---

### 4.5 条件生成（生成期逻辑）

```text
if env == "prod":
  api -> redis: get session
else:
  api -> memory: get session
end
```

说明：

- `if / else` 在 **生成阶段执行**
- 用于生成不同版本图（prod / dev / success / fail）
- Mermaid 只看到展开后的结果

---

### 4.6 循环生成（批量）

```text
for svc in [profile, billing, inbox]:
  api -> svc: GET /health
  svc --> api: 200
end
```

规则说明：

- `svc` 在 block 内替换
- 支持列表 / 简单 range
- 展开后生成多条消息

---

### 4.7 Mermaid 结构块映射

| DSL | Mermaid |
|----|--------|
| alt | alt |
| else | else |
| loop | loop |
| opt | opt |
| note left/right of X | note |

DSL 不引入新的视觉结构，只增强生成能力。

---

## 5. 静态检查（强烈建议）

在生成 Mermaid 前执行：

- ❌ 未声明的 participant
- ❌ 重复 participant ID
- ❌ 拼写不一致（`api` ≠ `ap1`）
- ❌ `def / call` 参数数量不匹配
- ❌ block（if / for / alt）未闭合
- ❌ 不支持的箭头类型

目标：

> **“画图也能像写代码一样有编译错误”**

---

## 6. 输出策略

### 6.1 第一阶段（MVP）

- 仅输出 `sequenceDiagram`
- 完全符合 Mermaid 官方语法
- 与现有渲染工具链无缝兼容

### 6.2 第二阶段（可选）

- `--target plantuml`
- `--target json`（供其它工具或二次处理）

---

## 7. CLI 设计

```bash
seqdsl build login.seqdsl \
  --env prod \
  -o login.mmd
```

可选参数：

- `--check-only`
- `--auto-participants`
- `--numbering`
- `--target mermaid|plantuml`

---

## 8. 技术选型建议

- 实现语言：**Racket**
- Parser：手写 / PEG / combinator
- AST：明确节点类型  
  - Participant  
  - Message  
  - Block（if / for / alt）
- 输出：纯文本 Mermaid

---

## 9. MVP 功能清单（必须实现）

- participants
- message
- def / call
- for
- if / else
- alt / loop
- include
- 基本静态检查

---

## 10. 明确的非目标（刻意不做）

- ❌ 自研布局算法
- ❌ 自研渲染器
- ❌ 修改 Mermaid 语法
- ❌ 图形化 UI 编辑器

---

## 11. 成功标准

- 单个序列图 ≥ 200 行仍可维护
- 同一 DSL 可生成多版本图
- Mermaid 原生工具链零改动
- DSL 可读性明显优于 Mermaid 原文

---

## 12. 一句话总结（给决策者）

> **通过一个上层 DSL 扩展 Mermaid 的表达能力，  
在不牺牲现有生态的前提下，大幅提升序列图的工程可维护性。**

---
