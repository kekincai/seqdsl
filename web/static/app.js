// SeqDSL Web Editor

const defaultCode = `# 用户登录流程

participants:
  user as "User"
  web as "Web Client"
  api as "API Server"
  db as "Database"

def auth(username):
  web -> api: POST /login({username})
  api -> db: findUser({username})
  db --> api: user data
  api --> web: 200 OK + token
end

user -> web: input credentials
call auth("alice")
web --> user: login success

for svc in [cache, queue]:
  api -> svc: ping
  svc --> api: pong
end
`;

// DOM
const editorEl = document.getElementById('editor');
const previewEl = document.getElementById('preview');
const errorEl = document.getElementById('error');
const statusEl = document.getElementById('status');
const saveBtn = document.getElementById('saveBtn');

// CodeMirror 编辑器
const editor = CodeMirror.fromTextArea(editorEl, {
    mode: 'seqdsl',
    lineNumbers: true,
    lineWrapping: true,
    tabSize: 2,
    indentWithTabs: false,
    indentUnit: 2,
    smartIndent: true,
    autofocus: true,
    extraKeys: {
        'Tab': function (cm) {
            cm.replaceSelection('  ', 'end');
        }
    }
});

editor.setValue(defaultCode);

// Mermaid 配置
mermaid.initialize({
    startOnLoad: false,
    theme: 'default',
    securityLevel: 'loose',
    sequence: {
        diagramMarginX: 30,
        diagramMarginY: 30,
        actorMargin: 80,
        width: 180,
        height: 50,
        useMaxWidth: true,
        mirrorActors: true
    }
});

// 防抖
function debounce(fn, delay) {
    let timer = null;
    return function (...args) {
        clearTimeout(timer);
        timer = setTimeout(() => fn.apply(this, args), delay);
    };
}

// 显示错误
function showError(msg) {
    errorEl.innerHTML = `<pre>${escapeHtml(msg)}</pre>`;
    errorEl.classList.add('show');
    statusEl.textContent = 'Error';
    statusEl.className = 'status error';
}

// 隐藏错误
function hideError() {
    errorEl.classList.remove('show');
    statusEl.textContent = 'Ready';
    statusEl.className = 'status success';
}

// HTML 转义
function escapeHtml(text) {
    const div = document.createElement('div');
    div.textContent = text;
    return div.innerHTML;
}

// 编译
async function compile() {
    const code = editor.getValue();
    statusEl.textContent = 'Compiling...';
    statusEl.className = 'status';

    try {
        const response = await fetch('/compile', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ code })
        });

        const result = await response.json();

        if (result.error) {
            showError(result.error);
            return;
        }

        hideError();
        renderMermaid(result.mermaid);

    } catch (err) {
        showError(`Connection error: ${err.message}`);
    }
}

// 渲染 Mermaid
let diagramId = 0;
async function renderMermaid(code) {
    try {
        const id = `diagram-${++diagramId}`;
        const { svg } = await mermaid.render(id, code);
        previewEl.innerHTML = svg;
    } catch (err) {
        showError(`Mermaid error:\n${err.message}`);
    }
}

// 保存 SVG
function saveSvg() {
    const svg = previewEl.querySelector('svg');
    if (!svg) {
        alert('No diagram to save');
        return;
    }

    // 克隆 SVG 并添加样式
    const clone = svg.cloneNode(true);
    clone.setAttribute('xmlns', 'http://www.w3.org/2000/svg');

    const svgData = new XMLSerializer().serializeToString(clone);
    const blob = new Blob([svgData], { type: 'image/svg+xml' });
    const url = URL.createObjectURL(blob);

    const a = document.createElement('a');
    a.href = url;
    a.download = 'sequence-diagram.svg';
    a.click();

    URL.revokeObjectURL(url);
}

// 事件监听
editor.on('change', debounce(compile, 400));
saveBtn.addEventListener('click', saveSvg);

// 初始编译
compile();