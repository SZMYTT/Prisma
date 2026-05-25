// ==UserScript==
// @name         Ollama Model Panel
// @namespace    nnl-ollama
// @version      1.0
// @description  Load/unload Ollama models from AnythingLLM
// @match        *://localhost:3001/*
// @match        *://127.0.0.1:3001/*
// @grant        GM_xmlhttpRequest
// @connect      100.76.139.41
// ==/UserScript==

(function () {
  'use strict';

  const OLLAMA = 'http://100.76.139.41:11434';

  // ── Styles ──────────────────────────────────────────────────────────────────
  const style = document.createElement('style');
  style.textContent = `
    #ollama-panel {
      position: fixed;
      bottom: 20px;
      right: 20px;
      z-index: 99999;
      background: #1e1e2e;
      border: 1px solid #313244;
      border-radius: 10px;
      padding: 12px 14px;
      width: 230px;
      font-family: system-ui, sans-serif;
      font-size: 13px;
      color: #cdd6f4;
      box-shadow: 0 4px 20px rgba(0,0,0,0.5);
    }
    #ollama-panel h4 {
      margin: 0 0 10px;
      font-size: 12px;
      text-transform: uppercase;
      letter-spacing: 1px;
      color: #89b4fa;
    }
    #ollama-status {
      display: flex;
      align-items: center;
      gap: 6px;
      margin-bottom: 10px;
      font-size: 12px;
      color: #a6adc8;
      min-height: 18px;
    }
    #ollama-dot {
      width: 8px;
      height: 8px;
      border-radius: 50%;
      background: #45475a;
      flex-shrink: 0;
    }
    #ollama-dot.loaded  { background: #a6e3a1; }
    #ollama-dot.loading { background: #f9e2af; animation: pulse 1s infinite; }
    @keyframes pulse { 0%,100%{opacity:1} 50%{opacity:.4} }
    #ollama-select {
      width: 100%;
      background: #313244;
      border: 1px solid #45475a;
      border-radius: 6px;
      color: #cdd6f4;
      padding: 5px 7px;
      font-size: 12px;
      margin-bottom: 8px;
      cursor: pointer;
    }
    .ollama-btn {
      width: 48%;
      padding: 6px 0;
      border: none;
      border-radius: 6px;
      font-size: 12px;
      font-weight: 600;
      cursor: pointer;
      transition: opacity .15s;
    }
    .ollama-btn:hover { opacity: .85; }
    .ollama-btn:disabled { opacity: .4; cursor: default; }
    #btn-load   { background: #89b4fa; color: #1e1e2e; }
    #btn-unload { background: #f38ba8; color: #1e1e2e; }
    #ollama-btns { display: flex; justify-content: space-between; }
  `;
  document.head.appendChild(style);

  // ── DOM ─────────────────────────────────────────────────────────────────────
  const panel = document.createElement('div');
  panel.id = 'ollama-panel';
  panel.innerHTML = `
    <h4>Ollama</h4>
    <div id="ollama-status"><div id="ollama-dot"></div><span id="ollama-label">Checking...</span></div>
    <select id="ollama-select"><option value="">Loading models…</option></select>
    <div id="ollama-btns">
      <button class="ollama-btn" id="btn-load">Load</button>
      <button class="ollama-btn" id="btn-unload">Unload</button>
    </div>
  `;
  document.body.appendChild(panel);

  const dot     = document.getElementById('ollama-dot');
  const label   = document.getElementById('ollama-label');
  const select  = document.getElementById('ollama-select');
  const btnLoad = document.getElementById('btn-load');
  const btnUnload = document.getElementById('btn-unload');

  // ── Helpers ──────────────────────────────────────────────────────────────────
  function get(path) {
    return new Promise((resolve, reject) => {
      GM_xmlhttpRequest({
        method: 'GET',
        url: OLLAMA + path,
        onload: r => resolve(JSON.parse(r.responseText)),
        onerror: reject,
      });
    });
  }

  function post(path, data) {
    return new Promise((resolve, reject) => {
      GM_xmlhttpRequest({
        method: 'POST',
        url: OLLAMA + path,
        headers: { 'Content-Type': 'application/json' },
        data: JSON.stringify(data),
        onload: r => resolve(r),
        onerror: reject,
      });
    });
  }

  // ── State ────────────────────────────────────────────────────────────────────
  function setStatus(state, text) {
    dot.className = state;   // '', 'loaded', 'loading'
    label.textContent = text;
  }

  async function refreshStatus() {
    try {
      const ps = await get('/api/ps');
      if (ps.models && ps.models.length > 0) {
        const name = ps.models[0].name;
        setStatus('loaded', name);
        // Sync dropdown to loaded model if it's in the list
        if ([...select.options].some(o => o.value === name)) {
          select.value = name;
        }
      } else {
        setStatus('', 'No model loaded');
      }
    } catch {
      setStatus('', 'Ollama unreachable');
    }
  }

  async function populateModels() {
    try {
      const data = await get('/api/tags');
      select.innerHTML = '';
      data.models.forEach(m => {
        const opt = document.createElement('option');
        opt.value = m.name;
        opt.textContent = m.name;
        select.appendChild(opt);
      });
    } catch {
      select.innerHTML = '<option value="">Cannot reach Ollama</option>';
    }
  }

  // ── Actions ──────────────────────────────────────────────────────────────────
  btnLoad.addEventListener('click', async () => {
    const model = select.value;
    if (!model) return;
    btnLoad.disabled = true;
    btnUnload.disabled = true;
    setStatus('loading', `Loading ${model}…`);
    try {
      await post('/api/generate', { model, keep_alive: -1 });
      await refreshStatus();
    } catch {
      setStatus('', 'Load failed');
    }
    btnLoad.disabled = false;
    btnUnload.disabled = false;
  });

  btnUnload.addEventListener('click', async () => {
    const model = select.value;
    if (!model) return;
    btnLoad.disabled = true;
    btnUnload.disabled = true;
    setStatus('loading', 'Unloading…');
    try {
      await post('/api/generate', { model, keep_alive: 0 });
      await refreshStatus();
    } catch {
      setStatus('', 'Unload failed');
    }
    btnLoad.disabled = false;
    btnUnload.disabled = false;
  });

  // ── Init ─────────────────────────────────────────────────────────────────────
  populateModels().then(refreshStatus);
  setInterval(refreshStatus, 30000);  // auto-refresh every 30s
})();
