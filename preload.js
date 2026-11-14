/**
 Puente seguro entre el proceso principal (Node) y el renderer (Chromium).
 Expone únicamente los canales IPC necesarios mediante contextBridge.
 Se manejan con ipcMain.handle() en main.js para definir la lógica de cada acción.
 */
const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('electronAPI', {

  /* -- Archivo -- */
  newFile:      ()          => ipcRenderer.invoke('file:new'),
  openFile:     ()          => ipcRenderer.invoke('file:open'),
  saveFile:     (content)   => ipcRenderer.invoke('file:save', content),
  saveFileAs:   (content)   => ipcRenderer.invoke('file:save-as', content),
  closeFile:    ()          => ipcRenderer.invoke('file:close'),

  /* -- Compilador -- */
  runPhase:     (phase, code) => ipcRenderer.invoke('compiler:run-phase', phase, code),
  compile:      (code)        => ipcRenderer.invoke('compiler:compile', code),

  /* -- Simulador TM -- */
  runTM:        (tmPath, dataCells) => ipcRenderer.invoke('tm:run', tmPath, dataCells),
  sendTMInput:  (text)        => ipcRenderer.send('tm:input', text),
  stopTM:       ()            => ipcRenderer.send('tm:stop'),
  onTMEvent:    (callback)    => ipcRenderer.on('tm:event', (_event, data) => callback(data)),

  /* -- AST -- */
  openAstWindow: (astData) => ipcRenderer.send('ast:open', astData),

  /* -- Semántico -- */
  exportSemanticReports: (reports) => ipcRenderer.invoke('semantic:export', reports),

  onAstData: (callback) => {
    ipcRenderer.on('ast:data', (_event, data) => callback(data));
  },

  /* -- Eventos del main → renderer -- */
  onMenuAction: (callback) => {
    ipcRenderer.on('menu-action', (_event, action) => callback(action));
  },

  onFileOpened: (callback) => {
    ipcRenderer.on('file-opened', (_event, data) => callback(data));
  },

  onFileSaved: (callback) => {
    ipcRenderer.on('file-saved', (_event, data) => callback(data));
  },

  /* -- Utilidades -- */
  getPlatform: () => process.platform,
});
