# SeqDSL - Mermaid 序列图增强 DSL

基于 Racket 实现的 Mermaid 序列图 DSL，支持片段复用、参数化、循环展开等功能。

## 特性

- 片段定义与调用 (`def` / `call`)
- 参数替换 `{param}`
- 循环展开 (`for ... in [...]`)
- 生成标准 Mermaid 代码

## 安装

```bash
# macOS
brew install racket
```

## 使用

```bash
racket seqdsl.rkt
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

for svc in [user-svc, order-svc]:
api -> svc: GET /health
svc --> api: 200 OK
end
```

## 生成结果

```mermaid
sequenceDiagram
    participant web as Web Client
    participant api as API Server
    participant db as Database

    web ->> api: POST /login(alice)
    api ->> db: findUser(alice)
    db -->> api: user data
    api -->> web: 200 OK
    api ->> user-svc: GET /health
    user-svc -->> api: 200 OK
    api ->> order-svc: GET /health
    order-svc -->> api: 200 OK
```

## 语法参考

| 语法 | 说明 |
|------|------|
| `participants:` | 开始参与者定义 |
| `id as "Name"` | 带别名的参与者 |
| `a -> b: msg` | 同步消息 |
| `a --> b: msg` | 响应消息 |
| `def name(params):` | 定义片段 |
| `call name("args")` | 调用片段 |
| `for var in [a, b]:` | 循环 |
| `end` | 结束块 |