#lang slideshow

;; ============================================================================
;; SeqDSL 项目演示文稿
;; 运行: racket slides/presentation.rkt
;; 或: slideshow slides/presentation.rkt
;; ============================================================================

(require slideshow/code
         pict
         pict/color)

;; ============================================================================
;; 样式定义
;; ============================================================================

(define title-color "midnightblue")
(define accent-color "steelblue")
(define code-bg-color "ivory")

(define (title-text str)
  (colorize (text str (cons 'bold 'default) 42) title-color))

(define (subtitle-text str)
  (colorize (text str 'default 28) accent-color))

(define (body-text str)
  (text str 'default 24))

(define (code-text str)
  (text str '(bold . modern) 20))

(define (bullet-item str)
  (hc-append 10 (colorize (text "•" 'default 24) accent-color) (body-text str)))

(define (code-block . lines)
  (cc-superimpose
   (filled-rectangle 600 (* 30 (length lines)) #:color code-bg-color #:draw-border? #t)
   (apply vl-append 5 (map code-text lines))))

;; ============================================================================
;; 幻灯片内容
;; ============================================================================

;; 封面
(slide
 #:title ""
 (vc-append 30
            (title-text "SeqDSL")
            (subtitle-text "基于 Racket 的 Mermaid 序列图增强 DSL")
            (blank 20)
            (body-text "让序列图像写代码一样可维护")
            (blank 40)
            (colorize (body-text "2025") "gray")))

;; 目录
(slide
 #:title "目录"
 (vl-append 20
            (bullet-item "1. 什么是 DSL？")
            (bullet-item "2. Racket 语言简介")
            (bullet-item "3. Mermaid 的痛点")
            (bullet-item "4. SeqDSL 解决方案")
            (bullet-item "5. 核心语法设计")
            (bullet-item "6. 实现原理")
            (bullet-item "7. Web 编辑器")
            (bullet-item "8. 演示与总结")))

;; DSL 介绍
(slide
 #:title "什么是 DSL？"
 (vl-append 25
            (body-text "DSL = Domain Specific Language（领域特定语言）")
            (blank 10)
            (bullet-item "针对特定问题域设计的小型语言")
            (bullet-item "比通用语言更简洁、更专注")
            (bullet-item "提高特定任务的开发效率")
            (blank 20)
            (subtitle-text "常见 DSL 示例：")
            (bullet-item "SQL - 数据库查询")
            (bullet-item "正则表达式 - 文本匹配")
            (bullet-item "Makefile - 构建系统")
            (bullet-item "CSS - 样式描述")))

;; DSL 分类
(slide
 #:title "DSL 的两种类型"
 (ht-append 50
            (vc-append 15
                       (subtitle-text "外部 DSL")
                       (blank 10)
                       (bullet-item "独立的语法和解析器")
                       (bullet-item "需要自己实现词法/语法分析")
                       (bullet-item "更灵活，学习成本高")
                       (blank 10)
                       (body-text "例：SQL, HTML, Mermaid"))
            (vc-append 15
                       (subtitle-text "内部 DSL")
                       (blank 10)
                       (bullet-item "嵌入在宿主语言中")
                       (bullet-item "利用宿主语言的语法")
                       (bullet-item "实现简单，受限于宿主")
                       (blank 10)
                       (body-text "例：RSpec, jQuery"))))

;; Racket 介绍
(slide
 #:title "为什么选择 Racket？"
 (vl-append 20
            (body-text "Racket 是一门「造语言的语言」")
            (blank 15)
            (bullet-item "Lisp 家族，语法极简")
            (bullet-item "强大的宏系统，适合构建 DSL")
            (bullet-item "丰富的标准库")
            (bullet-item "优秀的文档和教学资源")
            (bullet-item "跨平台，开源免费")
            (blank 20)
            (code-block
             "; Racket 基础语法"
             "(define x 42)           ; 定义变量"
             "(define (add a b)       ; 定义函数"
             "  (+ a b))"
             "(if (> x 0) \"yes\" \"no\") ; 条件表达式")))

;; Racket 核心概念
(slide
 #:title "Racket 核心概念"
 (vl-append 20
            (subtitle-text "一切皆表达式")
            (code-block
             "(+ 1 2)                  ; => 3"
             "(string-append \"a\" \"b\") ; => \"ab\""
             "(list 1 2 3)            ; => '(1 2 3)")
            (blank 15)
            (subtitle-text "函数式编程")
            (code-block
             "(map add1 '(1 2 3))     ; => '(2 3 4)"
             "(filter even? '(1 2 3 4)) ; => '(2 4)"
             "(foldl + 0 '(1 2 3))    ; => 6")))

;; Racket 字符串和正则
(slide
 #:title "Racket 字符串处理"
 (vl-append 20
            (subtitle-text "字符串操作")
            (code-block
             "(string-split \"a,b,c\" \",\") ; => '(\"a\" \"b\" \"c\")"
             "(string-trim \"  hi  \")      ; => \"hi\""
             "(string-replace \"ab\" \"a\" \"x\") ; => \"xb\"")
            (blank 15)
            (subtitle-text "正则表达式")
            (code-block
             "(regexp-match #rx\"[0-9]+\" \"abc123\")"
             "; => '(\"123\")"
             ""
             "(regexp-match #rx\"([a-z]+) ([0-9]+)\" \"foo 42\")"
             "; => '(\"foo 42\" \"foo\" \"42\")")))

;; Mermaid 痛点
(slide
 #:title "Mermaid 序列图的痛点"
 (vl-append 20
            (body-text "Mermaid 是流行的图表 DSL，但存在局限：")
            (blank 15)
            (bullet-item "❌ 无法复用重复的消息序列")
            (bullet-item "❌ 不支持参数化模板")
            (bullet-item "❌ 无法批量生成（循环）")
            (bullet-item "❌ 无静态检查（拼写错误不报错）")
            (bullet-item "❌ 大型图表难以维护")
            (blank 20)
            (colorize (body-text "当图超过 100 行，维护成本急剧上升") "firebrick")))

;; Mermaid 示例
(slide
 #:title "Mermaid 的重复问题"
 (vl-append 15
            (body-text "相似的认证流程需要重复写多次：")
            (blank 10)
            (code-block
             "sequenceDiagram"
             "    web ->> api: POST /login(alice)"
             "    api ->> db: findUser(alice)"
             "    db -->> api: user data"
             "    api -->> web: 200 OK"
             ""
             "    web ->> api: POST /login(bob)"
             "    api ->> db: findUser(bob)"
             "    db -->> api: user data"
             "    api -->> web: 200 OK")
            (blank 10)
            (colorize (body-text "如果有 10 个用户呢？") "firebrick")))

;; SeqDSL 解决方案
(slide
 #:title "SeqDSL 解决方案"
 (vl-append 20
            (body-text "设计一套上层 DSL，编译生成 Mermaid 代码")
            (blank 15)
            (bullet-item "✅ 片段复用 (def / call)")
            (bullet-item "✅ 参数化模板 ({param})")
            (bullet-item "✅ 循环展开 (for ... in [...])")
            (bullet-item "✅ 静态检查")
            (bullet-item "✅ 100% 兼容 Mermaid 生态")
            (blank 20)
            (subtitle-text "核心思想：预处理器模式")))

;; 架构图
(slide
 #:title "SeqDSL 架构"
 (vc-append 20
            (code-block
             "┌─────────────┐"
             "│ SeqDSL 文本  │  ← 人编写"
             "└──────┬──────┘"
             "       ↓"
             "┌──────────────┐"
             "│   解析器      │  ← 词法/语法分析"
             "└──────┬───────┘"
             "       ↓"
             "┌──────────────┐"
             "│   展开器      │  ← def/call/for 展开"
             "└──────┬───────┘"
             "       ↓"
             "┌──────────────┐"
             "│  代码生成器   │  ← 输出 Mermaid"
             "└──────────────┘")))

;; 语法设计 - 参与者
(slide
 #:title "语法设计：参与者"
 (vl-append 20
            (subtitle-text "SeqDSL 语法")
            (code-block
             "participants:"
             "  web as \"Web Client\""
             "  api as \"API Server\""
             "  db")
            (blank 20)
            (subtitle-text "生成的 Mermaid")
            (code-block
             "sequenceDiagram"
             "    participant web as Web Client"
             "    participant api as API Server"
             "    participant db")))

;; 语法设计 - 消息
(slide
 #:title "语法设计：消息"
 (vl-append 20
            (subtitle-text "箭头语法")
            (code-block
             "a -> b: 同步消息    ; 生成 a ->> b"
             "a --> b: 响应消息   ; 生成 a -->> b")
            (blank 20)
            (subtitle-text "示例")
            (code-block
             "user -> web: click login"
             "web -> api: POST /login"
             "api --> web: 200 OK"
             "web --> user: show success")))

;; 语法设计 - 片段
(slide
 #:title "语法设计：片段复用"
 (vl-append 15
            (subtitle-text "定义片段")
            (code-block
             "def auth(user):"
             "  web -> api: POST /login({user})"
             "  api -> db: findUser({user})"
             "  db --> api: user data"
             "  api --> web: 200 OK"
             "end")
            (blank 15)
            (subtitle-text "调用片段")
            (code-block
             "call auth(\"alice\")"
             "call auth(\"bob\")")))

;; 语法设计 - 循环
(slide
 #:title "语法设计：循环展开"
 (vl-append 15
            (subtitle-text "SeqDSL")
            (code-block
             "for svc in [user, order, payment]:"
             "  api -> svc: GET /health"
             "  svc --> api: 200 OK"
             "end")
            (blank 15)
            (subtitle-text "展开后的 Mermaid")
            (code-block
             "api ->> user: GET /health"
             "user -->> api: 200 OK"
             "api ->> order: GET /health"
             "order -->> api: 200 OK"
             "api ->> payment: GET /health"
             "payment -->> api: 200 OK")))

;; 实现原理 - 解析
(slide
 #:title "实现原理：解析器"
 (vl-append 15
            (body-text "使用正则表达式匹配各种语法结构")
            (blank 10)
            (code-block
             "; 匹配 def 定义"
             "(regexp-match"
             "  #rx\"^def +([a-zA-Z_]+) *\\\\(([^)]*)\\\\) *:\""
             "  \"def auth(user):\")"
             "; => '(\"def auth(user):\" \"auth\" \"user\")"
             ""
             "; 匹配消息"
             "(regexp-match"
             "  #rx\"^([a-z]+) *(->|-->) *([a-z]+) *: *(.+)\""
             "  \"web -> api: hello\")"
             "; => '(\"web -> api: hello\" \"web\" \"->\" \"api\" \"hello\")")))

;; 实现原理 - 状态机
(slide
 #:title "实现原理：状态机解析"
 (vl-append 15
            (body-text "用状态变量跟踪当前解析位置")
            (blank 10)
            (code-block
             "(define in-participants #f)  ; 在 participants 块内？"
             "(define in-def #f)           ; 在 def 块内？"
             "(define in-for #f)           ; 在 for 块内？"
             ""
             "(for ([line lines])"
             "  (cond"
             "    [(string=? line \"participants:\")"
             "     (set! in-participants #t)]"
             "    [(string=? line \"end\")"
             "     (set! in-def #f)]"
             "    ...))")))

;; 实现原理 - 展开
(slide
 #:title "实现原理：宏展开"
 (vl-append 15
            (body-text "call 和 for 在编译时展开，不是运行时")
            (blank 10)
            (code-block
             "; 参数替换"
             "(define (subst-params stmt params args)"
             "  (for/fold ([t text]) ([p params] [a args])"
             "    (string-replace t"
             "      (format \"{~a}\" p)  ; {user}"
             "      a)))                ; \"alice\""
             ""
             "; 循环展开"
             "(for ([item for-items])"
             "  (for ([stmt for-body])"
             "    (add-msg (subst-var stmt var item))))")))

;; Web 编辑器
(slide
 #:title "Web 实时编辑器"
 (vl-append 20
            (body-text "基于 Racket Web Server 的在线编辑器")
            (blank 15)
            (bullet-item "左侧：CodeMirror 代码编辑器")
            (bullet-item "右侧：Mermaid 实时渲染")
            (bullet-item "语法高亮")
            (bullet-item "错误提示")
            (bullet-item "导出 SVG")
            (blank 20)
            (code-block
             "# 启动服务器"
             "racket web/server.rkt"
             ""
             "# 访问 http://localhost:8080")))

;; Web 架构
(slide
 #:title "Web 编辑器架构"
 (vl-append 15
            (code-block
             "web/"
             "├── server.rkt       # Racket HTTP 服务器"
             "└── static/"
             "    ├── index.html   # 页面结构"
             "    ├── style.css    # 样式"
             "    ├── app.js       # 前端逻辑"
             "    └── seqdsl-mode.js  # 语法高亮")
            (blank 15)
            (subtitle-text "API 端点")
            (code-block
             "POST /compile"
             "  请求: { \"code\": \"...seqdsl...\" }"
             "  响应: { \"mermaid\": \"...\" }"
             "        或 { \"error\": \"...\" }")))

;; 使用方式
(slide
 #:title "使用方式"
 (vl-append 20
            (subtitle-text "命令行")
            (code-block
             "# 输出到终端"
             "racket seqdsl.rkt examples/login.seqdsl"
             ""
             "# 输出到文件"
             "racket seqdsl.rkt input.seqdsl -o output.mmd")
            (blank 20)
            (subtitle-text "Web 编辑器")
            (code-block
             "racket web/server.rkt"
             "# 打开 http://localhost:8080")))

;; 项目结构
(slide
 #:title "项目结构"
 (code-block
  "seqdsl/"
  "├── seqdsl.rkt           # 核心编译器"
  "├── README.md            # 文档"
  "├── examples/            # 示例文件"
  "│   ├── login.seqdsl"
  "│   ├── health-check.seqdsl"
  "│   ├── microservices.seqdsl"
  "│   ├── e-commerce.seqdsl"
  "│   └── large-demo.seqdsl  # 400+ 行示例"
  "├── web/                 # Web 编辑器"
  "│   ├── server.rkt"
  "│   └── static/"
  "└── slides/              # 本演示文稿"
  "    └── presentation.rkt"))

;; 学到了什么
(slide
 #:title "从这个项目学到什么"
 (vl-append 20
            (subtitle-text "Racket 语言")
            (bullet-item "函数式编程基础")
            (bullet-item "正则表达式处理")
            (bullet-item "状态机模式")
            (bullet-item "Web 服务器开发")
            (blank 15)
            (subtitle-text "DSL 设计")
            (bullet-item "语法设计原则")
            (bullet-item "解析器实现")
            (bullet-item "代码生成")
            (bullet-item "预处理器模式")))

;; 扩展方向
(slide
 #:title "可能的扩展方向"
 (vl-append 20
            (bullet-item "支持 if/else 条件生成")
            (bullet-item "支持 include 导入其他文件")
            (bullet-item "支持 alt/loop/opt 等 Mermaid 结构")
            (bullet-item "更完善的静态检查")
            (bullet-item "支持输出 PlantUML 格式")
            (bullet-item "VS Code 插件")
            (bullet-item "更好的错误提示（行号、位置）")))

;; 总结
(slide
 #:title "总结"
 (vl-append 25
            (body-text "SeqDSL 是一个实用的 DSL 项目示例")
            (blank 15)
            (bullet-item "解决了 Mermaid 序列图的复用问题")
            (bullet-item "展示了 Racket 构建 DSL 的能力")
            (bullet-item "代码简洁，约 200 行核心实现")
            (bullet-item "包含完整的 Web 编辑器")
            (blank 20)
            (colorize
             (body-text "「好的 DSL 让复杂的事情变简单」")
             accent-color)))

;; 结束
(slide
 #:title ""
 (vc-append 30
            (title-text "谢谢！")
            (blank 20)
            (body-text "项目地址：github.com/xxx/seqdsl")
            (blank 30)
            (subtitle-text "Q & A")))