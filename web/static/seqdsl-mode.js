// SeqDSL 语法高亮 for CodeMirror

CodeMirror.defineMode("seqdsl", function () {
    const keywords = /^(participants|def|end|call|for|in|if|else|alt|loop|opt|note|left|right|of|as)\b/;

    return {
        startState: function () {
            return {};
        },

        token: function (stream, state) {
            // 跳过空白
            if (stream.eatSpace()) return null;

            // 注释
            if (stream.match(/^#.*/)) {
                return "comment";
            }

            // 关键字
            if (stream.match(keywords)) {
                return "keyword";
            }

            // 箭头
            if (stream.match(/^(-->|->)/)) {
                return "arrow";
            }

            // 字符串
            if (stream.match(/^"[^"]*"/)) {
                return "string";
            }

            // 参数 {param}
            if (stream.match(/^\{[^}]+\}/)) {
                return "variable";
            }

            // 列表 [a, b]
            if (stream.match(/^\[[^\]]+\]/)) {
                return "string";
            }

            // 冒号
            if (stream.match(/^:/)) {
                return "punctuation";
            }

            // 标识符
            if (stream.match(/^[a-zA-Z_][a-zA-Z0-9_-]*/)) {
                return "variable";
            }

            stream.next();
            return null;
        },

        // 自动缩进
        indent: function (state, textAfter) {
            // end 关键字减少缩进
            if (/^\s*end\b/.test(textAfter)) {
                return 0;
            }
            return null;
        }
    };
});

CodeMirror.defineMIME("text/x-seqdsl", "seqdsl");