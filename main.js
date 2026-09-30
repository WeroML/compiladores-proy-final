/*
 main.js — Proceso principal de Electron.
 
 1. Crear la ventana del IDE.
 2. Registrar menús nativos (Archivo, Compilar).
 3. Manejar IPC (Inter-process communication) para operaciones de archivo y compilación.
 4. Invocar al compilador Python mediante System Calls (spawn).

 Para inciar: npm start
 */

const { app, BrowserWindow, Menu, ipcMain, dialog } = require('electron');
const path  = require('path');          // Rutas multiplataforma
const fs    = require('fs');
const { spawn } = require('child_process');

/* --Estado global-- */
let mainWindow   = null;
let astWindow    = null;
let lastAstData  = null;
let currentFile  = null;               // Ruta del archivo abierto

/* -- Utilidades -- */

// Devuelve 'python' en Windows o 'python3' en Mac/Linux 
const getPythonCommand = () =>
  process.platform === 'win32' ? 'python' : 'python3';

// Ruta base del directorio del compilador 
const compilerDir = () => path.join(__dirname, 'compiler');

/* -- Ventana principal -- */

function createWindow() {
  mainWindow = new BrowserWindow({
    width:  1440,
    height: 900,
    minWidth: 1024,
    minHeight: 680,
    title: 'Proyecto Compiladores',
    backgroundColor: '#1e1e2e',
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      spellcheck: false,
    },
  });

  mainWindow.loadFile('index.html');

  mainWindow.on('closed', () => { mainWindow = null; });
}

function openAstWindow(astData) {
  if (astData) {
    lastAstData = astData;
  }

  if (astWindow && !astWindow.isDestroyed()) {
    astWindow.focus();
    if (lastAstData) {
      astWindow.webContents.send('ast:data', lastAstData);
    }
    return;
  }

  astWindow = new BrowserWindow({
    width:  1200,
    height: 800,
    minWidth: 800,
    minHeight: 600,
    title: 'AST — Proyecto Compiladores',
    backgroundColor: '#1e1e2e',
    parent: mainWindow || undefined,
    webPreferences: {
      preload: path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration: false,
      spellcheck: false,
    },
  });

  astWindow.loadFile('tree.html');

  astWindow.on('closed', () => { astWindow = null; });

  astWindow.webContents.on('did-finish-load', () => {
    if (lastAstData) {
      astWindow.webContents.send('ast:data', lastAstData);
    }
  });
}

/* -- Menu nativo -- */

function buildMenu() {
  const isMac = process.platform === 'darwin';

  const template = [
    // En mac el primer menú es el nombre de la app
    ...(isMac ? [{
      label: app.name,
      submenu: [
        { role: 'about' },
        { type: 'separator' },
        { role: 'quit' },
      ],
    }] : []),

    /* ── Acciones de archivo ── */
    {
      label: 'Archivo',
      submenu: [
        { label: 'Nuevo',          accelerator: 'CmdOrCtrl+N', click: () => sendMenuAction('new')      },
        { label: 'Abrir',          accelerator: 'CmdOrCtrl+O', click: () => sendMenuAction('open')     },
        { type: 'separator' },
        { label: 'Guardar',        accelerator: 'CmdOrCtrl+S', click: () => sendMenuAction('save')     },
        { label: 'Guardar como…',  accelerator: 'CmdOrCtrl+Shift+S', click: () => sendMenuAction('save-as') },
        { type: 'separator' },
        { label: 'Cerrar archivo', accelerator: 'CmdOrCtrl+W', click: () => sendMenuAction('close')    },
        { type: 'separator' },
        { label: 'Salir', accelerator: isMac ? 'Cmd+Q' : 'Alt+F4', click: () => app.quit() },
      ],
    },

    /* ── Acciones de editar ── */
    {
      label: 'Editar',
      submenu: [
        { role: 'undo'      },
        { role: 'redo'      },
        { type: 'separator' },
        { role: 'cut'       },
        { role: 'copy'      },
        { role: 'paste'     },
        { role: 'selectAll' },
      ],
    },

    /* ── Acciones de compilar ── */
    {
      label: 'Compilar',
      submenu: [
        { label: 'Análisis Léxico',       accelerator: 'F5',  click: () => sendMenuAction('phase-lexico')       },
        { label: 'Análisis Sintáctico',    accelerator: 'F6',  click: () => sendMenuAction('phase-sintactico')   },
        { label: 'Análisis Semántico',     accelerator: 'F7',  click: () => sendMenuAction('phase-semantico')    },
        { label: 'Código Intermedio',      accelerator: 'F8',  click: () => sendMenuAction('phase-intermedio')   },
        { label: 'Hash Table',             accelerator: 'F9',  click: () => sendMenuAction('phase-hashtable')    },
        { type: 'separator' },
        { label: 'Ejecutar',              accelerator: 'F10', click: () => sendMenuAction('execute')             },
      ],
    },

    /* ── Acciones de ver ── */
    {
      label: 'Ver',
      submenu: [
        { role: 'reload'          },
        { role: 'toggleDevTools'   },
        { type: 'separator'        },
        { role: 'zoomIn'           },
        { role: 'zoomOut'          },
        { role: 'resetZoom'        },
        { type: 'separator'        },
        { role: 'togglefullscreen' },
      ],
    },
  ];

  //Crear el menú a partir de la plantilla y asignarlo a la aplicación
  Menu.setApplicationMenu(Menu.buildFromTemplate(template));
}

/** Envía una acción del menú al renderer */
function sendMenuAction(action) {
  if (mainWindow) mainWindow.webContents.send('menu-action', action);
}

/* -- IPC — Archivo -- */

ipcMain.handle('file:new', async () => {
  currentFile = null;
  return { filePath: null, content: '' };
});

ipcMain.handle('file:open', async () => {
  const { canceled, filePaths } = await dialog.showOpenDialog(mainWindow, {
    title: 'Abrir archivo',
    filters: [
      { name: 'Archivos de código', extensions: ['txt', 'src', 'c', 'py', 'java'] },
      //{ name: 'Todos los archivos', extensions: ['*'] }, Esto no está habilitado para evitar que el usuario abra archivos de tipos no compatibles por error
    ],
    properties: ['openFile'],
  });
  if (canceled || filePaths.length === 0) return null;

  const filePath = filePaths[0];
  const content  = fs.readFileSync(filePath, 'utf-8');
  currentFile    = filePath;

  return { filePath, content, fileName: path.basename(filePath) };
});

ipcMain.handle('file:save', async (_event, content) => {
  if (!currentFile) {
    // Si no hay archivo abierto, redirigir a "Guardar como…"
    return await saveAs(content);
  }
  fs.writeFileSync(currentFile, content, 'utf-8');
  return { filePath: currentFile, fileName: path.basename(currentFile) };
});

ipcMain.handle('file:save-as', async (_event, content) => {
  return await saveAs(content);
});

ipcMain.handle('file:close', async () => {
  currentFile = null;
  return true;
});

async function saveAs(content) {
  const { canceled, filePath } = await dialog.showSaveDialog(mainWindow, {
    title: 'Guardar como…',
    filters: [
      { name: 'Archivos de código', extensions: ['txt', 'src', 'c', 'py', 'java'] },
      // { name: 'Todos los archivos', extensions: ['*'] }, Esto no está habilitado para evitar que el usuario guarde archivos de tipos no compatibles por error
    ],
  });
  if (canceled || !filePath) return null;
  fs.writeFileSync(filePath, content, 'utf-8');
  currentFile = filePath;
  return { filePath, fileName: path.basename(filePath) };
}

/* -- IPC del compilador -- */

/*
Invoca una fase del compilador Python como proceso externo.
 
compiler/<phase>.py  recibe el código por stdin
               y devuelve JSON por stdout.
 
 Fases que se van a usar: lexico, sintactico, semantico, intermedio, hashtable
 */

 //Fases para correr el compilador
ipcMain.handle('compiler:run-phase', async (_event, phase, code) => {
  const scriptMap = {
    lexico: 'lexer.py',
    sintactico: 'sintactico.py',
    semantico: 'semantico.py',
    hashtable: 'semantico.py',   // La tabla hash es la tabla de símbolos del semántico
  };
  return runPythonScript(scriptMap[phase] || `${phase}.py`, code);
});

ipcMain.on('ast:open', (_event, astData) => {
  openAstWindow(astData);
});

// Guarda los reportes de texto del análisis semántico (evidencias de la fase)
ipcMain.handle('semantic:export', async (_event, reports) => {
  const { canceled, filePaths } = await dialog.showOpenDialog(mainWindow, {
    title: 'Carpeta para guardar las evidencias del análisis semántico',
    properties: ['openDirectory', 'createDirectory'],
  });
  if (canceled || filePaths.length === 0) return null;

  const dir = filePaths[0];
  Object.entries(reports || {}).forEach(([fileName, content]) => {
    fs.writeFileSync(path.join(dir, path.basename(fileName)), `${content}\n`, 'utf-8');
  });
  return { dir, files: Object.keys(reports || {}) };
});

ipcMain.handle('compiler:execute', async (_event, code) => {
  return runPythonScript('execute.py', code);
});

/*
 Ejecuta un script Python pasando `code` por stdin.
 Retorna { stdout, stderr, exitCode }.
 */
function runPythonScript(scriptName, code) {
  return new Promise((resolve) => {
    const python     = getPythonCommand();
    const scriptPath = path.join(compilerDir(), scriptName);

    // Verificar que el script exista antes de ejecutar
    if (!fs.existsSync(scriptPath)) {
      resolve({
        stdout: '',
        stderr: `[IDE] El módulo del compilador "${scriptName}" aún no existe.\nRuta esperada: ${scriptPath}`,
        exitCode: 1,
      });
      return;
    }

    const child = spawn(python, [scriptPath], {
      cwd: compilerDir(),
    });

    let stdout = '';
    let stderr = '';

    child.stdout.on('data', (data) => { stdout += data.toString(); });
    child.stderr.on('data', (data) => { stderr += data.toString(); });

    // Enviar el código fuente por stdin
    child.stdin.write(code);
    child.stdin.end();

    child.on('close', (exitCode) => {
      resolve({ stdout, stderr, exitCode });
    });

    child.on('error', (err) => {
      resolve({
        stdout: '',
        stderr: `[IDE] Error al ejecutar Python: ${err.message}`,
        exitCode: 1,
      });
    });
  });
}

/* -- Ciclo de vida de la aplicación Electron */

app.whenReady().then(() => {
  createWindow();
  buildMenu();

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});