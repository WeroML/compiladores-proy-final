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
let lastSemantic = null;   // Último resultado del análisis semántico
let lastCompile = null;    // Última compilación correcta (código .tm y .ci)
let lastCompiledSource = null;
let tmRunning = false;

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
        [/"(?:[^"\\]|\\.)*"/, 'string'],
        [/\b(?:if|then|else|end|do|while|until|switch|case|default|int|float|bool|main|cin|cout|true|false)\b/, 'keyword.reserved'],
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
      { token: 'string', foreground: 'A6E3A1' },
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
    updateStaleBanner();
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
      if (data.annotatedAst) {
        // Semántico y Hash Table comparten el mismo resultado
        showSemanticResults(data);
        if (phase === 'semantico') activateTab('bottom-tabs', 'tab-err-semantico');
      } else {
        populateRightPanel(map.rightTab, data, phase);
        if (map.errorTab && data.errors) {
          populateErrorPanel(map.errorTab, map.badge, data.errors);
        }
        setStatus('Compilación exitosa');
      }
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

/* -- Generación de código (.tm y .ci) -- */

// Compila el contenido actual del editor. Sólo si no hay errores se generan
// los archivos .ci y .tm; en caso contrario no se muestra ningún código previo.
async function compileProgram() {
  const code = editor.getValue();
  if (!code.trim()) {
    setStatus('Editor vacío', 'var(--yellow)');
    return null;
  }

  setStatusCompiling();
  const result = await window.electronAPI.compile(code);
  let data = null;
  try {
    data = JSON.parse(result.stdout);
  } catch {
    lastCompile = null;
    lastCompiledSource = null;
    populateRightPanelRaw('tab-intermedio', result.stderr || result.stdout || 'Error desconocido al compilar');
    setStatus('Error en compilación', 'var(--red)');
    return null;
  }

  populateErrorPanel('tab-err-lexico', 'badge-err-lexico', data.lexErrors || []);
  populateErrorPanel('tab-err-sintactico', 'badge-err-sintactico', data.syntaxErrors || []);
  populateErrorPanel('tab-err-semantico', 'badge-err-semantico', data.semanticErrors || []);

  if (data.ok) {
    lastCompile = data;
    lastCompiledSource = code;
    setStatus(`Código TM generado: ${data.instructions.length} instrucciones`);
  } else {
    lastCompile = null;
    lastCompiledSource = null;
    setStatus('No se generó código: hay errores', 'var(--red)');
  }
  renderCodePane(data);
  return data;
}

const STAGE_NAMES = {
  lexico: 'léxicos', sintactico: 'sintácticos', semantico: 'semánticos', generacion: 'de generación de código',
};

function renderCodePane(data) {
  const pane = document.getElementById('tab-intermedio');

  if (!data.ok) {
    const errores = [...(data.lexErrors || []), ...(data.syntaxErrors || []),
      ...(data.semanticErrors || []), ...(data.generationErrors || [])];
    pane.innerHTML = `
      <div class="code-error">
        <div class="code-error-title">✕ No se generó código TM</div>
        <div>El programa tiene errores ${STAGE_NAMES[data.stage] || ''}. El código intermedio y el código TM
        sólo se generan a partir de un árbol validado sin errores; corrígelos y vuelve a compilar.</div>
        <ul>${errores.slice(0, 12).map((e) => `<li>${e.line ? `<b>Ln ${e.line}${e.column ? `, Col ${e.column}` : ''}</b> · ` : ''}${escapeHtml(e.message || '')}</li>`).join('')}</ul>
      </div>`;
    return;
  }

  pane.innerHTML = `
    <div class="code-header">
      <span class="code-title">Código Intermedio · código TM generado</span>
      <span class="code-meta">${data.instructions.length} instrucciones</span>
      <span class="sem-spacer"></span>
      <button class="sem-btn" data-code-action="run" title="Compilar el fuente actual y ejecutarlo en la TM (F10)">▶ Ejecutar en TM</button>
    </div>
    <div class="code-path" title="${escapeHtml(data.tmPath)}">${escapeHtml(data.tmPath)}</div>
    <div class="sem-warning hidden" id="code-stale">El código fuente cambió después de esta compilación. Este código ya no corresponde al editor: vuelve a compilar (F8) o ejecuta (F10), que recompila automáticamente.</div>
    <div class="sub-tab-bar">
      <button class="sub-tab-btn active" data-sub="code-tm">Código TM (.tm)</button>
      <button class="sub-tab-btn" data-sub="code-ci">Código intermedio de tres direcciones (.ci)</button>
    </div>
    <div class="sub-pane active" data-pane="code-tm">
      <label class="code-sort"><input type="checkbox" id="code-sort"> Ordenar por dirección (sin comentarios)</label>
      <div id="code-tm-table">${buildTMTable(data, false)}</div>
    </div>
    <div class="sub-pane" data-pane="code-ci">
      <div class="code-path">${escapeHtml(data.ciPath)}</div>
      ${buildCITable(data.ci)}
    </div>`;
  updateStaleBanner();
}

const TM_LINE = /^\s*(\d+):\s+(\w+)\s+(\S+)\s*(?:\t(.*))?$/;

function opClass(op) {
  if (['LD', 'ST'].includes(op)) return 'op-mem';
  if (['LDA', 'LDC'].includes(op)) return 'op-load';
  if (op.startsWith('J')) return 'op-jump';
  if (['IN', 'OUT', 'HALT'].includes(op)) return 'op-io';
  return 'op-arith';
}

function buildTMTable(data, sorted) {
  let rows = '';
  if (sorted) {
    data.instructions.forEach((ins) => {
      rows += tmRow(ins.loc, ins.op, ins.operands, ins.comment);
    });
  } else {
    data.tm.split('\n').forEach((line) => {
      if (!line.trim()) return;
      if (line.startsWith('*')) {
        rows += `<tr class="tm-comment"><td></td><td colspan="3">${escapeHtml(line)}</td></tr>`;
        return;
      }
      const m = line.match(TM_LINE);
      if (m) rows += tmRow(m[1], m[2], m[3], m[4] || '');
    });
  }
  return `<table class="result-table tm-table">
    <thead><tr><th>Dirección</th><th>Instrucción</th><th>Operandos</th><th>Comentario</th></tr></thead>
    <tbody>${rows}</tbody></table>`;
}

function tmRow(loc, op, operands, comment) {
  return `<tr>
    <td class="tm-loc">${loc}</td>
    <td><span class="tm-op ${opClass(op)}">${escapeHtml(op)}</span></td>
    <td class="tm-operands">${escapeHtml(operands)}</td>
    <td class="tm-desc">${escapeHtml(comment)}</td>
  </tr>`;
}

function buildCITable(ci) {
  const lines = ci.split('\n').filter((l, i, arr) => !(i === arr.length - 1 && !l));
  return `<div class="ci-code">${lines.map((line, i) => {
    const cls = line.startsWith('#') ? 'ci-comment' : line.startsWith('label') ? 'ci-label' : '';
    return `<div class="ci-line ${cls}"><span class="ci-num">${i + 1}</span>${escapeHtml(line) || '&nbsp;'}</div>`;
  }).join('')}</div>`;
}

function updateStaleBanner() {
  const banner = document.getElementById('code-stale');
  if (!banner) return;
  const stale = lastCompiledSource !== null && editor.getValue() !== lastCompiledSource;
  banner.classList.toggle('hidden', !stale);
}

function initCodePane() {
  document.getElementById('tab-intermedio').addEventListener('click', (e) => {
    const sub = e.target.closest('.sub-tab-btn');
    if (sub) {
      const pane = e.currentTarget;
      pane.querySelectorAll('.sub-tab-btn').forEach((b) => b.classList.toggle('active', b === sub));
      pane.querySelectorAll('.sub-pane').forEach((p) => p.classList.toggle('active', p.dataset.pane === sub.dataset.sub));
      return;
    }
    const btn = e.target.closest('[data-code-action="run"]');
    if (btn) runExecute();
  });
  document.getElementById('tab-intermedio').addEventListener('change', (e) => {
    if (e.target.id === 'code-sort' && lastCompile) {
      document.getElementById('code-tm-table').innerHTML = buildTMTable(lastCompile, e.target.checked);
    }
  });
}

/* -- Ejecución en la TM -- */

// Ejecutar siempre recompila el fuente actual, para que el código que corre
// la TM corresponda al programa del editor.
async function runExecute() {
  if (tmRunning) window.electronAPI.stopTM();
  clearConsole();
  activateTab('bottom-tabs', 'tab-resultados');
  // Asegura espacio para ver las entradas y salidas de la TM
  const bottom = document.getElementById('bottom-panel');
  if (bottom.offsetHeight < 240) bottom.style.height = `${Math.min(260, window.innerHeight * 0.5)}px`;

  const data = await compileProgram();
  activateTab('right-tabs', 'tab-intermedio');
  if (!data) return;
  if (!data.ok) {
    const total = (data.lexErrors || []).length + (data.syntaxErrors || []).length +
      (data.semanticErrors || []).length + (data.generationErrors || []).length;
    logConsole(`No se ejecuta la TM: el programa tiene ${total} error(es) ${STAGE_NAMES[data.stage] || ''}. No se generó código.`, 'tm-error');
    return;
  }

  logConsole(`Compilación correcta · ${data.instructions.length} instrucciones TM`, 'tm-info');
  logConsole(`Archivo cargado en la TM: ${data.tmPath}`, 'tm-dim');
  const cells = Math.max(8, ...data.symbols.map((s) => s.loc + 1));
  tmRunning = true;
  setRunningUI(true);
  setStatus('Ejecutando en la TM…', 'var(--accent)');
  const started = await window.electronAPI.runTM(data.tmPath, cells);
  if (!started.ok) {
    tmRunning = false;
    setRunningUI(false);
    logConsole(started.message, 'tm-error');
  }
}

function buildConsole() {
  const pane = document.getElementById('tab-resultados');
  pane.innerHTML = `
    <div class="tm-console">
      <div class="tm-toolbar">
        <span class="tm-title">Simulador TM</span>
        <span class="sem-spacer"></span>
        <button class="sem-btn hidden" id="tm-stop">■ Detener</button>
      </div>
      <div class="tm-log" id="tm-log"><div class="tm-dim">Ejecuta el programa (F10) para compilarlo y correrlo en la TM.</div></div>
      <div class="tm-input-row hidden" id="tm-input-row">
        <label for="tm-input">IN ▸</label>
        <input id="tm-input" type="text" autocomplete="off" spellcheck="false" placeholder="Escribe un número y presiona Enter">
        <button class="sem-btn" id="tm-send">Enviar</button>
      </div>
    </div>`;

  const send = () => {
    const input = document.getElementById('tm-input');
    if (!input.value.trim()) return;
    window.electronAPI.sendTMInput(input.value.trim());
    input.value = '';
  };
  document.getElementById('tm-send').addEventListener('click', send);
  document.getElementById('tm-input').addEventListener('keydown', (e) => {
    if (e.key === 'Enter') send();
  });
  document.getElementById('tm-stop').addEventListener('click', () => window.electronAPI.stopTM());
}

function clearConsole() {
  document.getElementById('tm-log').innerHTML = '';
  showInput(false);
}

function logConsole(text, cls = '') {
  const log = document.getElementById('tm-log');
  const line = document.createElement('div');
  line.className = cls;
  line.textContent = text;
  log.appendChild(line);
  log.scrollTop = log.scrollHeight;
}

function logConsoleHtml(html) {
  const log = document.getElementById('tm-log');
  log.insertAdjacentHTML('beforeend', html);
  log.scrollTop = log.scrollHeight;
}

function showInput(visible) {
  const row = document.getElementById('tm-input-row');
  row.classList.toggle('hidden', !visible);
  if (visible) document.getElementById('tm-input').focus();
}

function setRunningUI(running) {
  document.getElementById('tm-stop').classList.toggle('hidden', !running);
  if (!running) showInput(false);
}

function handleTMEvent(event) {
  switch (event.type) {
    case 'start':
      logConsole(`▶ Ejecutando (${event.instructions} instrucciones)…`, 'tm-info');
      break;
    case 'input':
      logConsole(event.prompt ? `IN: ${event.prompt}` : `IN: la instrucción ${event.pc} solicita un número`, 'tm-in');
      showInput(true);
      break;
    case 'echo':
      logConsole(`IN ◂ ${event.value}`, 'tm-in');
      showInput(false);
      break;
    case 'invalid':
      logConsole(`Valor no válido: "${event.text}". Escribe un número entero o real.`, 'tm-error');
      showInput(true);
      break;
    case 'output':
      logConsole(`OUT ▸ ${event.value}`, 'tm-out');
      break;
    case 'end':
      tmRunning = false;
      setRunningUI(false);
      logConsole(`${event.result} · ${event.steps} instrucciones ejecutadas`, event.ok ? 'tm-ok' : 'tm-error');
      logConsoleHtml(buildFinalState(event));
      setStatus(event.ok ? 'Ejecución en TM finalizada' : 'Error durante la ejecución en TM', event.ok ? 'var(--green)' : 'var(--red)');
      break;
    case 'stopped':
      tmRunning = false;
      setRunningUI(false);
      logConsole('Ejecución detenida por el usuario.', 'tm-error');
      setStatus('Ejecución detenida', 'var(--yellow)');
      break;
    case 'error':
      logConsole(event.message, 'tm-error');
      break;
    case 'exit':
      tmRunning = false;
      setRunningUI(false);
      break;
    default:
      if (event.text) logConsole(event.text);
  }
}

// Registros y variables al terminar (dMem[loc] de cada variable de la tabla)
function buildFinalState(event) {
  const names = ['ac', 'ac1', '', '', '', 'gp', 'mp', 'pc'];
  const regs = event.registers.map((v, i) =>
    `<td><span class="tm-reg">${i}${names[i] ? ` (${names[i]})` : ''}</span> ${escapeHtml(v)}</td>`).join('');
  const symbols = (lastCompile && lastCompile.symbols) || [];
  const vars = symbols.map((s) => {
    let value = event.memory[s.loc] ?? '';
    if (s.type === 'bool' && (value === '0' || value === '1')) value += value === '1' ? ' (true)' : ' (false)';
    return `<tr><td>${s.loc}</td><td>${escapeHtml(s.name)}</td><td>${escapeHtml(s.type)}</td><td>${escapeHtml(value)}</td></tr>`;
  }).join('');
  return `
    <details class="tm-final">
      <summary>Estado final de la TM: registros y memoria de datos</summary>
      <div class="tm-final-title">Registros</div>
      <table class="tm-regs"><tr>${regs}</tr></table>
      ${vars ? `<div class="tm-final-title">Memoria de datos (variables, base gp = 5)</div>
      <table class="result-table tm-vars"><thead><tr><th>Dirección</th><th>Variable</th><th>Tipo</th><th>Valor</th></tr></thead>
      <tbody>${vars}</tbody></table>` : ''}
    </details>`;
}

/* -- Renderizado de paneles*/

function populateRightPanel(tabId, data, phase) {
  const pane = document.getElementById(tabId);
  if (!pane) return;

  if (phase === 'lexico' && data.tokens) {
    pane.innerHTML = buildTokenTable(data.tokens);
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

// Claves de metadatos que no forman parte de la estructura del árbol
const AST_META_KEYS = new Set(['type', 'line', 'column', 'sem']);

function renderAstNode(node, label, annotated = false) {
  if (node === null || node === undefined) {
    return `<details open><summary>${escapeHtml(label)}</summary><div class="ast-leaf">null</div></details>`;
  }

  if (Array.isArray(node)) {
    const children = node.map((child, index) => renderAstNode(child, `[${index}]`, annotated)).join('');
    return `<details open><summary>${escapeHtml(label)} [${node.length}]</summary>${children}</details>`;
  }

  if (typeof node !== 'object') {
    return `<details open><summary>${escapeHtml(label)}</summary><div class="ast-leaf">${escapeHtml(String(node))}</div></details>`;
  }

  const nodeType = node.type ? node.type : label;
  const entries = Object.entries(node).filter(([key]) => !AST_META_KEYS.has(key));
  const children = entries.map(([key, value]) => renderAstNode(value, key, annotated)).join('');
  let semHtml = '';
  if (annotated && node.sem) {
    const cls = node.sem.error ? 'sem-attrs sem-error' : 'sem-attrs';
    const title = [node.sem.regla, node.line ? `Línea ${node.line}, Col ${node.column}` : '']
      .filter(Boolean).join(' · ');
    semHtml = ` <span class="${cls}" title="${escapeHtml(title)}">${escapeHtml(formatSem(node.sem))}</span>`;
  }
  return `<details open><summary>${escapeHtml(nodeType)}${semHtml}</summary>${children}</details>`;
}

/* -- Análisis semántico -- */

const SEM_KEY_ORDER = ['tipo', 'dtype', 'val', 'conversion', 'ambito', 'loc', 'offset',
  'verificacion', 'rama', 'iteraciones', 'entrada', 'error'];

// JSON convierte 4.0 en 4; los valores float se muestran siempre con decimal
function formatValue(value, type) {
  if (value === null || value === undefined) return '—';
  if (typeof value === 'boolean') return value ? 'true' : 'false';
  if (type === 'float' && Number.isInteger(value)) return value.toFixed(1);
  return String(value);
}

function formatSemValue(value) {
  if (typeof value === 'boolean') return value ? 'true' : 'false';
  return String(value);
}

function formatSem(sem) {
  const parts = SEM_KEY_ORDER
    .filter((key) => sem[key] !== undefined && sem[key] !== null)
    .map((key) => `${key}: ${key === 'val' ? formatValue(sem.val, sem.tipo) : formatSemValue(sem[key])}`);
  return parts.length ? `⟨${parts.join(', ')}⟩` : '';
}

function showSemanticResults(data) {
  lastSemantic = data;
  const summary = data.summary || {};

  document.getElementById('tab-semantico').innerHTML = buildSemanticPanel(data);
  document.getElementById('tab-hashtable').innerHTML = buildHashTableView(data.symbolTable);

  // Los errores de todas las fases se muestran en su lista correspondiente
  populateErrorPanel('tab-err-lexico', 'badge-err-lexico', data.lexErrors || []);
  populateErrorPanel('tab-err-sintactico', 'badge-err-sintactico', data.syntaxErrors || []);
  populateErrorPanel('tab-err-semantico', 'badge-err-semantico', data.errors || []);

  if (summary.semanticErrors) {
    setStatus(`${summary.semanticErrors} error(es) semántico(s)`, 'var(--red)');
  } else if (!summary.valid) {
    setStatus('Sin errores semánticos (hay errores previos)', 'var(--yellow)');
  } else {
    setStatus('Análisis semántico correcto');
  }
}

function buildSemanticPanel(data) {
  const summary = data.summary || {};
  const semErrors = summary.semanticErrors || 0;
  const status = semErrors
    ? `<span class="sem-status bad">✕ ${semErrors} error(es) semántico(s)</span>`
    : '<span class="sem-status ok">✓ Sin errores semánticos</span>';
  const previous = (summary.lexErrors || summary.syntaxErrors)
    ? `<div class="sem-warning">El código tiene ${summary.lexErrors} error(es) léxico(s) y ${summary.syntaxErrors} sintáctico(s); el análisis se realizó sobre el AST recuperado.</div>`
    : '';

  return `
    <div class="sem-summary">
      ${status}
      <span class="sem-count">Símbolos: ${summary.symbols || 0}</span>
      <span class="sem-spacer"></span>
      <button class="sem-btn" data-sem-action="graph" title="Ver AST original y anotado en el visor gráfico">Árbol gráfico</button>
      <button class="sem-btn" data-sem-action="export" title="Guardar AST, AST anotado, tabla y errores en archivos .txt">Exportar evidencias</button>
    </div>
    ${previous}
    <div class="sub-tab-bar">
      <button class="sub-tab-btn active" data-sub="sem-anotado">AST anotado</button>
      <button class="sub-tab-btn" data-sub="sem-original">AST original</button>
      <button class="sub-tab-btn" data-sub="sem-tabla">Tabla de símbolos</button>
      <button class="sub-tab-btn" data-sub="sem-recorrido">Recorrido</button>
    </div>
    <div class="sub-pane active" data-pane="sem-anotado">
      <div class="ast-tree">${renderAstNode(data.annotatedAst, 'AST', true)}</div>
    </div>
    <div class="sub-pane" data-pane="sem-original">
      <div class="ast-tree">${renderAstNode(data.ast, 'AST')}</div>
    </div>
    <div class="sub-pane" data-pane="sem-tabla">${buildSymbolTable(data.symbolTable)}</div>
    <div class="sub-pane" data-pane="sem-recorrido">${buildTraceTable(data.trace || [])}</div>`;
}

function buildSymbolTable(table) {
  const symbols = (table && table.symbols) || [];
  if (!symbols.length) return '<div class="placeholder"><span>No hay identificadores declarados</span></div>';

  let html = `<table class="result-table">
    <thead><tr>
      <th>#</th><th>Nombre</th><th>Tipo</th><th>Ámbito</th><th>Dirección</th>
      <th>Desplaz.</th><th>Tamaño</th><th>Valor</th><th>Líneas</th>
    </tr></thead><tbody>`;
  symbols.forEach((s, i) => {
    html += `<tr>
      <td>${i + 1}</td>
      <td>${escapeHtml(s.name)}</td>
      <td>${escapeHtml(s.type)}</td>
      <td>${escapeHtml(s.scope)}</td>
      <td>${s.loc}</td>
      <td>${s.offset}</td>
      <td>${s.size} B</td>
      <td>${escapeHtml(formatValue(s.value, s.type))}</td>
      <td>${escapeHtml(s.lines.join(', '))}</td>
    </tr>`;
  });
  return html + '</tbody></table>';
}

function buildTraceTable(trace) {
  if (!trace.length) return '<div class="placeholder"><span>Sin pasos registrados</span></div>';

  let html = `<table class="result-table">
    <thead><tr><th>Paso</th><th>Línea</th><th>Acción</th><th>Detalle</th></tr></thead><tbody>`;
  trace.forEach((t) => {
    html += `<tr>
      <td>${t.step}</td>
      <td>${t.line ?? ''}</td>
      <td><span class="trace-action trace-${escapeHtml(t.action.toLowerCase())}">${escapeHtml(t.action)}</span></td>
      <td>${escapeHtml(t.detail)}</td>
    </tr>`;
  });
  return html + '</tbody></table>';
}

function buildHashTableView(table) {
  if (!table || !table.symbols || !table.symbols.length) {
    return '<div class="placeholder"><span>Tabla vacía</span></div>';
  }

  let html = `<table class="result-table">
    <thead><tr>
      <th>Bucket</th><th>Nombre</th><th>Tipo</th><th>Ámbito</th><th>Dirección</th><th>Valor</th><th>Líneas</th>
    </tr></thead><tbody>`;
  [...table.symbols].sort((a, b) => a.bucket - b.bucket).forEach((s) => {
    html += `<tr>
      <td>${s.bucket}</td>
      <td>${escapeHtml(s.name)}</td>
      <td>${escapeHtml(s.type)}</td>
      <td>${escapeHtml(s.scope)}</td>
      <td>${s.loc}</td>
      <td>${escapeHtml(formatValue(s.value, s.type))}</td>
      <td>${escapeHtml(s.lines.join(', '))}</td>
    </tr>`;
  });
  html += '</tbody></table>';

  html += `<div class="hash-chains"><div class="hash-title">Tabla hash de ${table.size} posiciones · encadenamiento</div>`;
  table.buckets.forEach((b) => {
    html += `<div class="hash-chain"><span class="hash-index">[${b.index}]</span> → ${escapeHtml(b.chain.join(' → '))}</div>`;
  });
  return html + '</div>';
}

function initSemanticPanel() {
  document.getElementById('tab-semantico').addEventListener('click', async (e) => {
    const sub = e.target.closest('.sub-tab-btn');
    if (sub) {
      const pane = e.currentTarget;
      pane.querySelectorAll('.sub-tab-btn').forEach((b) => b.classList.toggle('active', b === sub));
      pane.querySelectorAll('.sub-pane').forEach((p) => p.classList.toggle('active', p.dataset.pane === sub.dataset.sub));
      return;
    }

    const btn = e.target.closest('.sem-btn');
    if (!btn || !lastSemantic) return;
    if (btn.dataset.semAction === 'graph') {
      window.electronAPI.openAstWindow({ original: lastSemantic.ast, annotated: lastSemantic.annotatedAst });
    } else if (btn.dataset.semAction === 'export') {
      const saved = await window.electronAPI.exportSemanticReports(lastSemantic.reports);
      if (saved) setStatus(`Evidencias guardadas en ${saved.dir}`);
    }
  });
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
    case 'phase-intermedio':
      compileProgram().then(() => activateTab('right-tabs', 'tab-intermedio'));
      break;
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
  initSemanticPanel();
  initCodePane();
  buildConsole();
  window.electronAPI.onTMEvent(handleTMEvent);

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
