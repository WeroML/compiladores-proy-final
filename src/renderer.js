/*
 renderer.js — Lógica del proceso renderer.
 
1. Inicializar Monaco Editor.
2. Gestionar el sistema de pestañas (derecho e inferior).
3. Manejar acciones del menú/toolbar (IPC desde preload).
4. Invocar fases del compilador y distribuir resultados a paneles.
5. Redimensionar el panel inferior con drag.

global monaco, electronAPI */


/* -- Estado -- */
let editor       = null;   // Instancia de Monaco Editor
let isModified   = false;
let currentFileName = 'Sin título';
let lastAst = null;

/* -- Referencias DOM -- */
const $ = (sel) => document.querySelector(sel);
const $$ = (sel) => document.querySelectorAll(sel);

const editorContainer = $('#editor-container');
const fileNameEl      = $('#file-name');
const modifiedDot     = $('#modified-dot');
const cursorPosEl     = $('#cursor-position');
const filePathStatus  = $('#file-path-status');
const compilerStatus  = $('#compiler-status');
const platformInfo    = $('#platform-info');
const toolbarTitle    = $('#toolbar-title');


// Mapeo del IDE con nuestro lenguaje personalizado para resaltar sintaxis y mostrar errores de forma amigable. 
// Se registra como un lenguaje nuevo en Monaco.
const COMPILER_LANGUAGE_ID = 'compiler-custom';

function registerCompilerLanguage() {
  monaco.languages.register({ id: COMPILER_LANGUAGE_ID });

  monaco.languages.setMonarchTokensProvider(COMPILER_LANGUAGE_ID, {
    defaultToken: '',
    ignoreCase: false,
    tokenizer: {
      root: [
        [/\/\*/, 'comment.block', '@comment'],
        [/\/\/.*$/, 'comment.line'],
        [/\b(?:if|else|end|do|while|switch|case|default|int|float|bool|main|cin|cout)\b/, 'keyword.reserved'],
        [/\b\d+\.\d+\b/, 'number.real'],
        [/\b\d+\b/, 'number.integer'],
        [/\+\+/, 'operator.arithmetic'],
        [/--/, 'operator.arithmetic'],
        [/[+\-*/%^]/, 'operator.arithmetic'],
        [/<=|>=|!=|==/, 'operator.logicalrelational'],
        [/[<>]/, 'operator.logicalrelational'],
        [/&&|\|\||!/, 'operator.logicalrelational'],
        [/=/, 'operator.assignment'],
        [/[(){};,:"']/, 'delimiter.symbol'],
        [/\b[A-Za-z][A-Za-z0-9]*\b/, 'identifier'],
      ],
      comment: [
        [/[^*]+/, 'comment.block'],
        [/\*\//, 'comment.block', '@pop'],
        [/./, 'comment.block'],
      ],
    },
  });

  monaco.editor.defineTheme('compiler-theme', {
    base: 'vs-dark',
    inherit: true,
    rules: [
      { token: 'number.real', foreground: 'F5C542' },
      { token: 'number.integer', foreground: 'F5C542' },
      { token: 'identifier', foreground: '8BD5CA' },
      { token: 'comment.line', foreground: '6C7086' },
      { token: 'comment.block', foreground: '6C7086' },
      { token: 'keyword.reserved', foreground: 'CBA6F7' },
      { token: 'operator.arithmetic', foreground: 'FAB387' },
      { token: 'operator.logicalrelational', foreground: '74C7EC' },
    ],
    colors: {
      'editor.background': '#1E1E2E',
      'editorLineNumber.foreground': '#6C7086',
      'editorLineNumber.activeForeground': '#CDD6F4',
    },
  });
}

/* -- Editor Monaco -- */

function initMonaco() {
  registerCompilerLanguage();

  editor = monaco.editor.create(editorContainer, {
    value: '// Escribe tu código aquí\n',
    language: COMPILER_LANGUAGE_ID,
    theme: 'compiler-theme',
    fontFamily: "'JetBrains Mono', 'Fira Code', 'Cascadia Code', 'Consolas', monospace",
    fontSize: 14,
    lineNumbers: 'on',
    minimap: { enabled: false },
    scrollBeyondLastLine: false,
    wordWrap: 'off',
    automaticLayout: true,
    renderLineHighlight: 'all',
    cursorBlinking: 'smooth',
    cursorSmoothCaretAnimation: 'on',
    smoothScrolling: true,
    padding: { top: 8, bottom: 8 },
    bracketPairColorization: { enabled: true },
    suggest: { showMethods: false, showFunctions: false },
  });

  // Actualizar posición del cursor en status bar
  editor.onDidChangeCursorPosition((e) => {
    const pos = e.position;
    cursorPosEl.textContent = `Ln ${pos.lineNumber}, Col ${pos.column}`;
  });

  // Detectar modificaciones
  editor.onDidChangeModelContent(() => {
    if (!isModified) {
      isModified = true;
      modifiedDot.classList.add('visible');
      updateTitle();
    }
  });
}

/* -- Extras para la UI -- */

function updateTitle() {
  const mod = isModified ? ' ●' : '';
  fileNameEl.textContent = currentFileName + mod;
  toolbarTitle.textContent = `${currentFileName}${mod} — Proyecto Compiladores`;
}

function markSaved() {
  isModified = false;
  modifiedDot.classList.remove('visible');
  updateTitle();
}

function setStatus(text, color = 'var(--green)') {
  compilerStatus.innerHTML = `
    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">
      ${color === 'var(--green)'
        ? '<polyline points="20 6 9 17 4 12"/>'
        : '<circle cx="12" cy="12" r="10"/><line x1="12" y1="8" x2="12" y2="12"/><line x1="12" y1="16" x2="12.01" y2="16"/>'}
    </svg>
    <span>${text}</span>`;
  compilerStatus.style.color = color;
}

function setStatusCompiling() {
  compilerStatus.innerHTML = `<div class="spinner"></div><span>Compilando…</span>`;
  compilerStatus.style.color = 'var(--accent)';
}

/* -- Sistema de Pestañas  -- */

function initTabs() {
  // Para cada contenedor de tabs (derecha e inferior), agregar listener de click
  document.querySelectorAll('.tab-bar').forEach((bar) => {
    bar.addEventListener('click', (e) => {
      const btn = e.target.closest('.tab-btn');
      if (!btn) return;

      const tabId = btn.dataset.tab;
      const contentArea = bar.nextElementSibling ||
                          bar.parentElement.querySelector('.tab-content-area');

      // Desactivar todos los tabs y panes de este grupo
      bar.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
      contentArea.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));

      // Activar el seleccionado
      btn.classList.add('active');
      const pane = document.getElementById(tabId);
      if (pane) pane.classList.add('active');
    });
  });
}

/* -- Acciones de Archivo -- */

async function handleNew() {
  const result = await window.electronAPI.newFile();
  editor.setValue('');
  currentFileName = 'Sin título';
  isModified = false;
  modifiedDot.classList.remove('visible');
  filePathStatus.textContent = 'Sin archivo';
  updateTitle();
}

async function handleOpen() {
  const result = await window.electronAPI.openFile();
  if (!result) return;
  editor.setValue(result.content);
  currentFileName = result.fileName;
  filePathStatus.textContent = result.filePath;
  markSaved();
}

async function handleSave() {
  const content = editor.getValue();
  const result = await window.electronAPI.saveFile(content);
  if (!result) return;
  currentFileName = result.fileName;
  filePathStatus.textContent = result.filePath;
  markSaved();
}

async function handleSaveAs() {
  const content = editor.getValue();
  const result = await window.electronAPI.saveFileAs(content);
  if (!result) return;
  currentFileName = result.fileName;
  filePathStatus.textContent = result.filePath;
  markSaved();
}

async function handleClose() {
  await window.electronAPI.closeFile();
  editor.setValue('');
  currentFileName = 'Sin título';
  isModified = false;
  modifiedDot.classList.remove('visible');
  filePathStatus.textContent = 'Sin archivo';
  updateTitle();
}

/* --Acciones del compilador */

// Mapeo de fase → { rightTab, errorTab } */
const PHASE_MAP = {
  'lexico':     { rightTab: 'tab-lexico',     errorTab: 'tab-err-lexico',     badge: 'badge-err-lexico'     },
  'sintactico': { rightTab: 'tab-sintactico',  errorTab: 'tab-err-sintactico', badge: 'badge-err-sintactico' },
  'semantico':  { rightTab: 'tab-semantico',   errorTab: 'tab-err-semantico',  badge: 'badge-err-semantico'  },
  'intermedio': { rightTab: 'tab-intermedio',   errorTab: null,                 badge: null                   },
  'hashtable':  { rightTab: 'tab-hashtable',    errorTab: null,                 badge: null                   },
};

//función para ejecutar una fase del compilador, recibe el nombre de la fase como argumento (lexico, sintactico, semantico, intermedio, hashtable)
async function runPhase(phase, openWindow = false) {
  const code = editor.getValue();
  if (!code.trim()) {
    setStatus('Editor vacío', 'var(--yellow)');
    return;
  }

  setStatusCompiling();

  const result = await window.electronAPI.runPhase(phase, code);
  const map    = PHASE_MAP[phase];

  if (result.exitCode === 0 && result.stdout) {
    // Intentar parsear JSON del compilador
    try {
      const data = JSON.parse(result.stdout);
      if (phase === 'sintactico' && data.ast) {
        lastAst = data.ast;
        if (openWindow) {
          window.electronAPI.openAstWindow(lastAst);
        }
      }
      populateRightPanel(map.rightTab, data, phase);
      if (map.errorTab && data.errors) {
        populateErrorPanel(map.errorTab, map.badge, data.errors);
      }
      setStatus('Compilación exitosa');
    } catch {
      if (phase === 'sintactico') {
        lastAst = null;
      }
      // Si no es JSON, mostrar como texto plano
      populateRightPanelRaw(map.rightTab, result.stdout);
      setStatus('Compilación exitosa');
    }
  } else {
    // Error o módulo no encontrado
    if (phase === 'sintactico') {
      lastAst = null;
    }
    if (map.errorTab) {
      populateErrorPanelRaw(map.errorTab, map.badge, result.stderr || 'Error desconocido');
    }
    populateRightPanelRaw(map.rightTab, result.stderr || 'Sin resultados');
    setStatus('Error en compilación', 'var(--red)');
  }

  // Activar la pestaña correspondiente
  activateTab('right-tabs', map.rightTab);
}

// Función para ejecutar el código (fase "execute")
async function runExecute() {
  const code = editor.getValue();
  if (!code.trim()) {
    setStatus('Editor vacío', 'var(--yellow)');
    return;
  }

  setStatusCompiling();
  const result = await window.electronAPI.runExecute(code);

  const pane = document.getElementById('tab-resultados');
  if (result.exitCode === 0) {
    pane.innerHTML = `<pre style="white-space:pre-wrap;margin:0;color:var(--green);">${escapeHtml(result.stdout || 'Ejecución completada sin salida.')}</pre>`;
    setStatus('Ejecución exitosa');
  } else {
    pane.innerHTML = `<pre style="white-space:pre-wrap;margin:0;color:var(--red);">${escapeHtml(result.stderr || 'Error durante la ejecución.')}</pre>`;
    setStatus('Error en ejecución', 'var(--red)');
  }

  activateTab('bottom-tabs', 'tab-resultados');
}

/* -- Renderizado de paneles*/

function populateRightPanel(tabId, data, phase) {
  const pane = document.getElementById(tabId);
  if (!pane) return;

  if (phase === 'lexico' && data.tokens) {
    pane.innerHTML = buildTokenTable(data.tokens);
  } else if (phase === 'hashtable' && data.symbols) {
    pane.innerHTML = buildHashTable(data.symbols);
  } else if (phase === 'sintactico' && data.ast) {
    pane.innerHTML = renderAstTree(data.ast);
  } else if (phase === 'sintactico' && data.tree) {
    pane.innerHTML = `<pre style="white-space:pre-wrap;margin:0;">${escapeHtml(
      typeof data.tree === 'string' ? data.tree : JSON.stringify(data.tree, null, 2)
    )}</pre>`;
  } else {
    pane.innerHTML = `<pre style="white-space:pre-wrap;margin:0;">${escapeHtml(
      JSON.stringify(data, null, 2)
    )}</pre>`;
  }
}

function populateRightPanelRaw(tabId, text) {
  const pane = document.getElementById(tabId);
  if (!pane) return;
  pane.innerHTML = `<pre style="white-space:pre-wrap;margin:0;color:var(--text-dim);">${escapeHtml(text)}</pre>`;
}

function populateErrorPanel(tabId, badgeId, errors) {
  const pane  = document.getElementById(tabId);
  const badge = badgeId ? document.getElementById(badgeId) : null;
  if (!pane) return;

  if (!errors || errors.length === 0) {
    pane.innerHTML = '<div class="placeholder"><span>Sin errores</span></div>';
    if (badge) { badge.textContent = '0'; badge.classList.add('hidden'); }
    return;
  }

  pane.innerHTML = errors.map(err => `
    <div class="error-item" data-line="${err.line || ''}" data-col="${err.column || ''}">
      <span class="error-icon error">✕</span>
      <span class="error-message">${escapeHtml(err.message || err)}</span>
      <span class="error-location">${err.line ? `Ln ${err.line}` : ''}${err.column ? `, Col ${err.column}` : ''}</span>
    </div>
  `).join('');

  if (badge) {
    badge.textContent = errors.length;
    badge.classList.remove('hidden');
  }

  // Hacer clic en error navega al editor
  pane.querySelectorAll('.error-item').forEach(item => {
    item.addEventListener('click', () => {
      const line = parseInt(item.dataset.line);
      const col  = parseInt(item.dataset.col) || 1;
      if (line && editor) {
        editor.setPosition({ lineNumber: line, column: col });
        editor.revealLineInCenter(line);
        editor.focus();
      }
    });
  });
}

// Versión sin parseo de errores, muestra el texto tal cual (para errores de compilación o módulos no encontrados)
function populateErrorPanelRaw(tabId, badgeId, text) {
  const pane  = document.getElementById(tabId);
  const badge = badgeId ? document.getElementById(badgeId) : null;
  if (!pane) return;

  pane.innerHTML = `
    <div class="error-item">
      <span class="error-icon error">✕</span>
      <span class="error-message">${escapeHtml(text)}</span>
    </div>`;

  if (badge) {
    badge.textContent = '1';
    badge.classList.remove('hidden');
  }
}

function renderAstTree(ast) {
  if (!ast) {
    return '<div class="placeholder"><span>Sin arbol sintactico</span></div>';
  }
  return `<div class="ast-tree">${renderAstNode(ast, 'AST')}</div>`;
}

function renderAstNode(node, label) {
  if (node === null || node === undefined) {
    return `<details open><summary>${escapeHtml(label)}</summary><div class="ast-leaf">null</div></details>`;
  }

  if (Array.isArray(node)) {
    const children = node.map((child, index) => renderAstNode(child, `[${index}]`)).join('');
    return `<details open><summary>${escapeHtml(label)} [${node.length}]</summary>${children}</details>`;
  }

  if (typeof node !== 'object') {
    return `<details open><summary>${escapeHtml(label)}</summary><div class="ast-leaf">${escapeHtml(String(node))}</div></details>`;
  }

  const nodeType = node.type ? node.type : label;
  const entries = Object.entries(node).filter(([key]) => key !== 'type');
  const children = entries.map(([key, value]) => renderAstNode(value, key)).join('');
  return `<details open><summary>${escapeHtml(nodeType)}</summary>${children}</details>`;
}

function buildTokenTable(tokens) {
  if (!tokens.length) return '<div class="placeholder"><span>No se encontraron tokens</span></div>';

  let html = `<table class="result-table">
    <thead><tr>
      <th>#</th><th>Token</th><th>Lexema</th><th>Línea</th><th>Columna</th>
    </tr></thead><tbody>`;

  tokens.forEach((t, i) => {
    html += `<tr>
      <td>${i + 1}</td>
      <td>${escapeHtml(t.type || t.token || '')}</td>
      <td>${escapeHtml(t.value || t.lexeme || '')}</td>
      <td>${t.line || ''}</td>
      <td>${t.column || ''}</td>
    </tr>`;
  });

  html += '</tbody></table>';
  return html;
}

function buildHashTable(symbols) {
  if (!symbols.length) return '<div class="placeholder"><span>Tabla vacía</span></div>';

  let html = `<table class="result-table">
    <thead><tr>
      <th>#</th><th>Nombre</th><th>Tipo</th><th>Valor</th><th>Scope</th>
    </tr></thead><tbody>`;

  symbols.forEach((s, i) => {
    html += `<tr>
      <td>${i + 1}</td>
      <td>${escapeHtml(s.name || '')}</td>
      <td>${escapeHtml(s.type || '')}</td>
      <td>${escapeHtml(String(s.value ?? ''))}</td>
      <td>${escapeHtml(s.scope || '')}</td>
    </tr>`;
  });

  html += '</tbody></table>';
  return html;
}

/* -- Navegación de pestañas -- */

function activateTab(barId, tabId) {
  const bar = document.getElementById(barId);
  if (!bar) return;
  const contentArea = bar.nextElementSibling ||
                      bar.parentElement.querySelector('.tab-content-area');

  bar.querySelectorAll('.tab-btn').forEach(b => b.classList.remove('active'));
  contentArea.querySelectorAll('.tab-pane').forEach(p => p.classList.remove('active'));

  const btn = bar.querySelector(`[data-tab="${tabId}"]`);
  const pane = document.getElementById(tabId);
  if (btn) btn.classList.add('active');
  if (pane) pane.classList.add('active');
}

/* -- Toolbar -- */

function initToolbar() {
  document.getElementById('toolbar').addEventListener('click', (e) => {
    const btn = e.target.closest('.toolbar-btn');
    if (!btn) return;
    const action = btn.dataset.action;
    if (action) handleAction(action);
  });

  // Botón de cerrar en la pestaña del archivo
  document.getElementById('tab-close-btn').addEventListener('click', () => {
    handleAction('close');
  });
}

/* -- Menú → Acciones  -- */

function handleAction(action) {
  switch (action) {
    case 'new':      handleNew();    break;
    case 'open':     handleOpen();   break;
    case 'save':     handleSave();   break;
    case 'save-as':  handleSaveAs(); break;
    case 'close':    handleClose();  break;
    case 'exit':     window.close(); break;
    case 'phase-lexico':     runPhase('lexico');     break;
    case 'phase-sintactico': runPhase('sintactico', false); break;
    case 'ast-grafico':      runPhase('sintactico', true);  break;
    case 'phase-semantico':  runPhase('semantico');  break;
    case 'phase-intermedio': runPhase('intermedio'); break;
    case 'phase-hashtable':  runPhase('hashtable');  break;
    case 'execute':  runExecute(); break;
  }
}

/* -- Resize del Panel Inferior -- */

function initResize() {
  const handle  = document.getElementById('bottom-resize');
  const bottom  = document.getElementById('bottom-panel');
  let startY, startH;

  handle.addEventListener('mousedown', (e) => {
    startY = e.clientY;
    startH = bottom.offsetHeight;
    handle.classList.add('active');

    const onMove = (e) => {
      const diff = startY - e.clientY;
      const newH = Math.min(Math.max(startH + diff, 80), window.innerHeight * 0.5);
      bottom.style.height = newH + 'px';
    };

    const onUp = () => {
      handle.classList.remove('active');
      document.removeEventListener('mousemove', onMove);
      document.removeEventListener('mouseup', onUp);
    };

    document.addEventListener('mousemove', onMove);
    document.addEventListener('mouseup', onUp);
  });
}

/* -- Utilidades -- */

function escapeHtml(str) {
  const div = document.createElement('div');
  div.textContent = str;
  return div.innerHTML;
}

/* -- Inicialización -- */

document.addEventListener('DOMContentLoaded', () => {
  initMonaco();
  initTabs();
  initToolbar();
  initResize();

  // Mostrar plataforma en status bar
  const platform = window.electronAPI.getPlatform();
  const platformLabel = platform === 'darwin' ? 'macOS' : platform === 'win32' ? 'Windows' : 'Linux';
  platformInfo.textContent = platformLabel;

  // Escuchar acciones del menú nativo
  window.electronAPI.onMenuAction((action) => {
    handleAction(action);
  });

  setStatus('Listo');
});
