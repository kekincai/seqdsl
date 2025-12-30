#lang racket

;; ============================================================================
;; SeqDSL Web Server
;; ============================================================================
;; 
;; 运行: racket web/server.rkt
;; 访问: http://localhost:8080
;; ============================================================================

(require web-server/servlet
         web-server/servlet-env
         web-server/http/request-structs
         json
         racket/runtime-path)

;; 加载 seqdsl 编译器
(require (file "../seqdsl.rkt"))

;; 静态文件目录
(define-runtime-path static-path "static")

;; 编译 SeqDSL
(define (compile-seqdsl code)
  (with-handlers ([exn:fail? (lambda (e) (cons 'error (exn-message e)))])
    (cons 'ok (seqdsl->mermaid code))))

;; MIME 类型
(define (path->mime path)
  (define ext (path-get-extension path))
  (cond
    [(equal? ext #".html") TEXT/HTML-MIME-TYPE]
    [(equal? ext #".css") #"text/css; charset=utf-8"]
    [(equal? ext #".js") #"application/javascript; charset=utf-8"]
    [else #"application/octet-stream"]))

;; 静态文件服务
(define (serve-static path)
  (define file-path (build-path static-path path))
  (if (file-exists? file-path)
      (response/full 200 #"OK" (current-seconds) (path->mime file-path) '()
                     (list (file->bytes file-path)))
      (response/full 404 #"Not Found" (current-seconds) TEXT/HTML-MIME-TYPE '()
                     (list #"Not Found"))))

;; JSON 响应
(define (json-response data)
  (response/full 200 #"OK" (current-seconds) #"application/json; charset=utf-8" '()
                 (list (string->bytes/utf-8 (jsexpr->string data)))))

;; 解析请求 body
(define (request->json req)
  (define body (request-post-data/raw req))
  (if body
      (with-handlers ([exn:fail? (lambda (e) (hash))])
        (string->jsexpr (bytes->string/utf-8 body)))
      (hash)))

;; 路由
(define (start req)
  (define path (url->string (request-uri req)))
  (define method (request-method req))
  
  (cond
    ;; 首页
    [(or (string=? path "/") (string=? path "/index.html"))
     (serve-static "index.html")]
    
    ;; 编译 API
    [(and (string=? path "/compile") (equal? method #"POST"))
     (define body (request->json req))
     (define code (hash-ref body 'code ""))
     (define result (compile-seqdsl code))
     (if (eq? (car result) 'ok)
         (json-response (hash 'mermaid (cdr result)))
         (json-response (hash 'error (cdr result))))]
    
    ;; 静态文件
    [(string-prefix? path "/static/")
     (serve-static (substring path 8))]
    
    ;; 404
    [else
     (response/full 404 #"Not Found" (current-seconds) TEXT/HTML-MIME-TYPE '()
                    (list #"Not Found"))]))

;; 启动
(module+ main
  (printf "SeqDSL Web Server\n")
  (printf "Open http://localhost:8080\n\n")
  
  (serve/servlet start
                 #:port 8080
                 #:listen-ip #f
                 #:servlet-path "/"
                 #:servlet-regexp #rx""
                 #:command-line? #t
                 #:launch-browser? #f))