#lang racket

;; ============================================================================
;; SeqDSL - Mermaid 序列图增强 DSL
;; ============================================================================
;; 
;; 这是一个用 Racket 实现的 DSL（领域特定语言），用于生成 Mermaid 序列图。
;; 
;; DSL 设计思路：
;; 1. 定义一套简洁的语法来描述序列图
;; 2. 解析输入文本，识别各种语法结构
;; 3. 展开宏（def/call, for 循环）
;; 4. 生成标准 Mermaid 代码
;;
;; Racket 基础知识：
;; - #lang racket    声明使用 Racket 语言
;; - (require ...)   导入模块，类似 Python 的 import
;; - (define x 1)    定义变量
;; - (define (f x) ...) 定义函数
;; - (set! x 2)      修改变量（Racket 默认不可变，set! 是特殊操作）
;; - (if cond then else) 条件表达式
;; - (cond [c1 e1] [c2 e2] ...) 多分支条件
;; - (for ([x list]) ...) 循环
;; - (cons a b)      构造 pair，(cons 1 '()) = '(1)
;; - (car pair)      取 pair 的第一个元素
;; - (cdr pair)      取 pair 的第二个元素
;; - (first lst)     取列表第一个元素
;; - '()             空列表
;; - (list 1 2 3)    创建列表
;; - (hash-set! h k v) 设置哈希表
;; - (hash-ref h k)  获取哈希表值
;; ============================================================================

(require racket/string  ;; 字符串操作：string-split, string-trim, string-replace 等
         racket/hash)   ;; 哈希表操作

;; ============================================================================
;; 主函数：将 SeqDSL 文本转换为 Mermaid 代码
;; ============================================================================

(define (seqdsl->mermaid input)
  ;; 按换行符分割输入文本为行列表
  ;; string-split 返回字符串列表
  (define lines (string-split input "\n"))
  
  ;; ========== 状态变量 ==========
  ;; Racket 中变量默认不可变，但可以用 define 创建可变绑定
  ;; 然后用 set! 修改它们
  
  ;; 参与者列表，每个元素是 (id . display-name) 的 pair
  ;; pair 用 cons 创建，用 car/cdr 访问
  (define participants '())  ;; '() 是空列表
  
  ;; 片段定义存储，key 是片段名，value 是 (params . body)
  ;; make-hash 创建可变哈希表
  (define fragments (make-hash))
  
  ;; 生成的 Mermaid 消息行
  (define result-lines '())
  
  ;; ========== 解析状态机 ==========
  ;; 用布尔变量跟踪当前解析状态
  
  (define in-participants #f)  ;; 是否在 participants: 块内
  (define in-def #f)           ;; 是否在 def 块内
  (define def-name "")         ;; 当前 def 的名称
  (define def-params '())      ;; 当前 def 的参数列表
  (define def-body '())        ;; 当前 def 的消息体
  (define in-for #f)           ;; 是否在 for 块内
  (define for-var "")          ;; for 循环变量名
  (define for-items '())       ;; for 循环的项目列表
  (define for-body '())        ;; for 循环体
  
  ;; ========== 辅助函数 ==========
  
  ;; 添加一条消息到结果
  ;; stmt 是 (from arrow to text) 的列表
  (define (add-msg stmt)
    ;; first, second, third, fourth 分别取列表的第1-4个元素
    (define from (first stmt))
    (define arrow (second stmt))
    (define to (third stmt))
    (define text (fourth stmt))
    
    ;; 转换箭头符号：DSL 的 -> 变成 Mermaid 的 ->>
    ;; cond 是多分支条件，类似 switch/case
    (define ma (cond [(string=? arrow "->") "->>"]    ;; 同步消息
                     [(string=? arrow "-->") "-->>"]  ;; 响应消息
                     [else arrow]))                    ;; 其他保持不变
    
    ;; cons 在列表头部添加元素（比 append 高效）
    ;; format 类似 printf，~a 是占位符
    (set! result-lines 
          (cons (format "    ~a ~a ~a: ~a" from ma to text) 
                result-lines)))
  
  ;; 替换片段参数
  ;; 将 stmt 中的参数占位符 {param} 替换为实际值
  (define (subst-params stmt params args)
    (define from (first stmt))
    (define arrow (second stmt))
    (define to (third stmt))
    (define text (fourth stmt))
    
    ;; 内部函数：替换标识符
    ;; 如果 id 在 params 中，返回对应的 arg
    (define (subst-id id)
      ;; index-of 返回元素在列表中的位置，不存在返回 #f
      (define idx (index-of params id))
      (if idx 
          (list-ref args idx)  ;; list-ref 按索引取元素
          id))                  ;; 不在参数中，保持原样
    
    ;; for/fold 是带累加器的循环
    ;; 初始值是 text，每次迭代用 string-replace 替换一个参数
    (define new-text
      (for/fold ([t text])           ;; t 是累加器，初始值为 text
                ([p params] [a args]) ;; 同时遍历 params 和 args
        (string-replace t (format "{~a}" p) a)))
    
    ;; 返回替换后的新语句
    (list (subst-id from) arrow (subst-id to) new-text))
  
  ;; 替换 for 循环变量
  (define (subst-var stmt var val)
    (define from (first stmt))
    (define arrow (second stmt))
    (define to (third stmt))
    (define text (fourth stmt))
    
    ;; 如果 from/to 等于循环变量，替换为当前值
    (list (if (string=? from var) val from)
          arrow
          (if (string=? to var) val to)
          (string-replace text var val)))
  
  ;; ========== 主解析循环 ==========
  ;; 逐行解析输入
  
  (for ([line lines])
    ;; string-trim 去除首尾空白
    (define t (string-trim line))
    
    ;; cond 多分支条件判断
    (cond
      ;; 跳过空行
      [(string=? t "") (void)]  ;; void 表示"什么都不做"
      
      ;; 跳过注释（以 # 开头）
      [(string-prefix? t "#") (void)]
      
      ;; ===== participants: 块开始 =====
      [(string=? t "participants:")
       (set! in-participants #t)]
      
      ;; ===== end 关键字 =====
      [(string=? t "end")
       (cond
         ;; 结束 def 块：保存片段定义
         [in-def
          ;; hash-set! 设置哈希表键值
          ;; reverse 反转列表（因为我们用 cons 是倒序添加的）
          (hash-set! fragments def-name (cons def-params (reverse def-body)))
          (set! in-def #f)]
         
         ;; 结束 for 块：展开循环
         [in-for
          ;; 嵌套 for：外层遍历 items，内层遍历 body
          (for ([item for-items])
            (for ([stmt (reverse for-body)])
              ;; 替换变量并添加消息
              (add-msg (subst-var stmt for-var item))))
          (set! in-for #f)]
         
         ;; 其他情况：结束 participants 块
         [else (set! in-participants #f)])]
      
      ;; ===== 其他语法 =====
      [else
       ;; 使用正则表达式匹配各种语法
       ;; regexp-match 返回匹配结果列表，第一个是完整匹配，后面是捕获组
       ;; 如果不匹配返回 #f
       ;;
       ;; 正则说明：
       ;; ^        行首
       ;; +        一个或多个（注意：Racket 中用 " +" 而不是 "\\s+"）
       ;; *        零个或多个
       ;; [...]    字符类
       ;; (...)    捕获组
       ;; [^...]   否定字符类
       
       ;; def name(params): 片段定义
       (define m-def (regexp-match #rx"^def +([a-zA-Z_][a-zA-Z0-9_]*) *\\(([^)]*)\\) *:" t))
       
       ;; for var in [items]: 循环
       (define m-for (regexp-match #rx"^for +([a-zA-Z_][a-zA-Z0-9_]*) +in +\\[([^]]+)\\] *:" t))
       
       ;; call name("args") 片段调用
       (define m-call (regexp-match #rx"^call +([a-zA-Z_][a-zA-Z0-9_]*) *\\(([^)]*)\\)" t))
       
       ;; from -> to: message 消息
       (define m-msg (regexp-match #rx"^([a-zA-Z_][a-zA-Z0-9_-]*) *(->|-->) *([a-zA-Z_][a-zA-Z0-9_-]*) *: *(.+)" t))
       
       ;; id as "Name" 带别名的参与者
       (define m-part-alias (regexp-match #rx"^([a-zA-Z_][a-zA-Z0-9_-]*) +as +\"([^\"]+)\"" t))
       
       ;; id 简单参与者
       (define m-part-simple (regexp-match #rx"^([a-zA-Z_][a-zA-Z0-9_-]*)$" t))
       
       ;; 根据匹配结果处理
       (cond
         ;; ----- def 定义 -----
         [m-def
          (set! in-participants #f)
          (set! in-def #t)
          ;; second 取第一个捕获组（片段名）
          (set! def-name (second m-def))
          ;; third 取第二个捕获组（参数字符串）
          ;; 如果为空，参数列表为 '()
          ;; 否则按逗号分割并 trim 每个参数
          (set! def-params 
                (if (string=? (string-trim (third m-def)) "") 
                    '()
                    (map string-trim (string-split (third m-def) ","))))
          (set! def-body '())]
         
         ;; ----- for 循环 -----
         [m-for
          (set! in-participants #f)
          (set! in-for #t)
          (set! for-var (second m-for))
          ;; 解析 [a, b, c] 为列表
          (set! for-items (map string-trim (string-split (third m-for) ",")))
          (set! for-body '())]
         
         ;; ----- call 调用 -----
         [m-call
          (set! in-participants #f)
          (define name (second m-call))
          ;; 解析参数，去除引号
          (define args 
            (if (string=? (string-trim (third m-call)) "") 
                '()
                (map (lambda (s) (string-trim s "\""))  ;; lambda 是匿名函数
                     (map string-trim (string-split (third m-call) ",")))))
          
          ;; 如果片段存在，展开它
          (when (hash-has-key? fragments name)
            (define frag (hash-ref fragments name))
            (define params (car frag))   ;; car 取 pair 的第一个元素
            (define body (cdr frag))     ;; cdr 取 pair 的第二个元素
            ;; 遍历片段体，替换参数并添加消息
            (for ([stmt body])
              (add-msg (subst-params stmt params args))))]
         
         ;; ----- 消息 -----
         [m-msg
          ;; 构造消息元组 (from arrow to text)
          (define stmt (list (second m-msg) (third m-msg) (fourth m-msg) (fifth m-msg)))
          (cond
            ;; 在 def 块内：添加到 def-body
            [in-def (set! def-body (cons stmt def-body))]
            ;; 在 for 块内：添加到 for-body
            [in-for (set! for-body (cons stmt for-body))]
            ;; 否则：直接输出
            [else 
             (set! in-participants #f)
             (add-msg stmt)])]
         
         ;; ----- 带别名的参与者 -----
         [(and in-participants m-part-alias)
          ;; cons 创建 (id . display-name) pair
          (set! participants 
                (cons (cons (second m-part-alias) (third m-part-alias)) 
                      participants))]
         
         ;; ----- 简单参与者 -----
         [(and in-participants m-part-simple)
          ;; display-name 为 #f 表示没有别名
          (set! participants 
                (cons (cons (second m-part-simple) #f) 
                      participants))])])) 
  
  ;; ========== 生成输出 ==========
  
  ;; 生成参与者声明行
  ;; for/list 是返回列表的 for 循环
  (define participant-lines
    (for/list ([p (reverse participants)])  ;; reverse 因为我们是倒序添加的
      (if (cdr p)  ;; cdr 是 display-name，如果存在
          (format "    participant ~a as ~a" (car p) (cdr p))
          (format "    participant ~a" (car p)))))
  
  ;; 组装最终输出
  ;; append 连接多个列表
  ;; string-join 用换行符连接字符串列表
  (string-join 
   (append (list "sequenceDiagram")           ;; Mermaid 头部
           participant-lines                   ;; 参与者声明
           (if (null? participants) '() (list ""))  ;; 空行分隔
           (reverse result-lines))             ;; 消息（reverse 恢复正序）
   "\n"))

;; ============================================================================
;; 导出函数供外部使用
;; ============================================================================
;; provide 声明模块的公开接口
(provide seqdsl->mermaid)

;; ============================================================================
;; 命令行接口
;; ============================================================================
;; module+ main 定义程序入口点
;; 只有直接运行此文件时才会执行

(module+ main
  ;; current-command-line-arguments 返回命令行参数向量
  ;; vector->list 转换为列表便于处理
  (define args (vector->list (current-command-line-arguments)))
  
  (define output-file #f)
  (define input-file #f)
  
  ;; 手动解析命令行参数
  ;; let loop 定义一个可递归调用的局部函数
  (let loop ([args args])
    (cond
      [(null? args) (void)]  ;; 参数处理完毕
      
      ;; 处理 -o / --output 选项
      [(or (string=? (car args) "-o") 
           (string=? (car args) "--output"))
       (when (pair? (cdr args))  ;; 确保后面还有参数
         (set! output-file (cadr args))  ;; cadr = (car (cdr ...))
         (loop (cddr args)))]             ;; cddr = (cdr (cdr ...))
      
      ;; 其他参数作为输入文件
      [else
       (set! input-file (car args))
       (loop (cdr args))]))
  
  ;; 检查输入文件
  (unless input-file
    (displayln "Usage: racket seqdsl.rkt <input.seqdsl> [-o output.mmd]")
    (exit 1))
  
  (unless (file-exists? input-file)
    (eprintf "Error: file not found: ~a\n" input-file)
    (exit 1))
  
  ;; 读取、转换、输出
  (define content (file->string input-file))  ;; 读取整个文件为字符串
  (define result (seqdsl->mermaid content))
  
  (if output-file
      ;; 写入文件
      (begin
        (with-output-to-file output-file
          (lambda () (displayln result))
          #:exists 'replace)  ;; 覆盖已存在的文件
        (printf "Generated: ~a\n" output-file))
      ;; 输出到 stdout
      (displayln result)))