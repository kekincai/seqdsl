# SeqDSL - Mermaid 序列图增强 DSL

基于 Racket 实现的 Mermaid 序列图 DSL，支持片段复用、参数化、循环展开等功能。

## 特性

- 片段定义与调用 (`def` / `call`)
- 参数替换 `{param}`
- 循环展开 (`for ... in [...]`)
- 生成标准 Mermaid 代码
- Web 实时编辑器

## 安装

```bash
# macOS
brew install racket
```

## 命令行使用

```bash
# 输出到终端
racket seqdsl.rkt examples/login.seqdsl

# 输出到文件
racket seqdsl.rkt examples/login.seqdsl -o output.mmd
```

## Web 编辑器

提供实时编译预览的 Web 界面。

### 启动服务器

```bash
racket web/server.rkt
```

### 访问

打开浏览器访问 http://localhost:8080

### 功能

- 左侧代码编辑器，支持语法高亮
- 右侧实时预览 Mermaid 序列图
- 自动编译（400ms 防抖）
- 错误提示
- 导出 SVG 图片

### 文件结构

```
web/
├── server.rkt          # Racket Web 服务器
└── static/
    ├── index.html      # 页面
    ├── style.css       # 样式
    ├── app.js          # 前端逻辑
    └── seqdsl-mode.js  # CodeMirror 语法高亮
```

## 语法示例

```
participants:
  web as "Web Client"
  api as "API Server"
  db as "Database"

def auth(user):
  web -> api: POST /login({user})
  api -> db: findUser({user})
  db --> api: user data
  api --> web: 200 OK
end

call auth("alice")

for svc in [cache, queue]:
  api -> svc: ping
  svc --> api: pong
end
```

## 语法参考

| 语法 | 说明 |
|------|------|
| `# comment` | 注释 |
| `participants:` | 开始参与者定义 |
| `id as "Name"` | 带别名的参与者 |
| `a -> b: msg` | 同步消息 |
| `a --> b: msg` | 响应消息 |
| `def name(params):` | 定义片段 |
| `call name("args")` | 调用片段 |
| `for var in [a, b]:` | 循环 |
| `end` | 结束块 |

## 示例文件

- `examples/login.seqdsl` - 登录流程
- `examples/health-check.seqdsl` - 健康检查
- `examples/microservices.seqdsl` - 微服务调用
- `examples/e-commerce.seqdsl` - 电商流程
- `examples/large-demo.seqdsl` - 完整电商平台（400+ 行）

## 演示文稿

项目包含一个用 Racket Slideshow 编写的演示文稿，介绍 DSL 概念、Racket 语言和 SeqDSL 实现原理。

```bash
# 运行演示文稿
slideshow slides/presentation.rkt
```

内容包括：
- DSL 概念介绍
- Racket 语言基础
- Mermaid 痛点分析
- SeqDSL 语法设计
- 实现原理（解析器、状态机、宏展开）
- Web 编辑器架构