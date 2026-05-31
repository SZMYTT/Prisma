import React from 'react';
import { Server } from 'lucide-react';
import type { GridTask, GridNode, QueueDepth } from '../types';
import { getCapBadge } from '../helpers';

interface OverviewTabProps {
  nodes: GridNode[];
  tasks: GridTask[];
  queueDepths: QueueDepth[];
  setSelectedTask: (task: GridTask) => void;
}

export default function OverviewTab({ nodes, tasks, queueDepths, setSelectedTask }: OverviewTabProps) {
  const totalTokens = tasks.reduce((a, t) => a + (t.total_tokens || 0), 0);
  const runningTasks = tasks.filter(t => t.status === 'RUNNING');
  const withTps = tasks.filter(t => (t.tokens_per_sec || 0) > 0);
  const avgTps = withTps.length > 0 ? withTps.reduce((a, t) => a + (t.tokens_per_sec || 0), 0) / withTps.length : 0;

  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h2 className="page-title">Fleet Coordinator</h2>
          <p className="page-subtitle">Real-time resource allocation and task swarm depth monitoring.</p>
        </div>
      </div>

      <div className="stats-row">
        {[
          { label: 'Nodes Online',  val: nodes.length,                                suf: '',     col: 'success' },
          { label: 'Queue Depth',   val: queueDepths.reduce((a, c) => a + c.count, 0), suf: '',     col: '' },
          { label: 'Total Tokens',  val: totalTokens >= 1000 ? `${(totalTokens / 1000).toFixed(1)}k` : totalTokens, suf: ' tok', col: 'gold' },
          { label: 'Avg Speed',     val: avgTps.toFixed(1),                            suf: ' t/s', col: 'success' },
        ].map(m => (
          <div key={m.label} className="stat-card text-left">
            <span className="stat-label block">{m.label}</span>
            <div className={`stat-value mt-1 ${m.col}`}>{m.val}<span className="stat-unit">{m.suf}</span></div>
          </div>
        ))}
      </div>

      {runningTasks.length > 0 && (
        <div className="inference-strip">
          {runningTasks.map(t => (
            <button key={t.id} onClick={() => setSelectedTask(t)} className="inference-pill">
              <span className="inference-dot"></span>
              <span>{t.id.slice(0, 8)}</span>
              {t.target_model && <span className="inference-model">[{t.target_model}]</span>}
              {t.node_id && <span className="inference-node">→ {t.node_id}</span>}
            </button>
          ))}
        </div>
      )}

      <div>
        <h3 className="section-label mb-4 block">Registered Fleet Nodes</h3>
        <div className="nodes-grid">
          {nodes.length > 0 ? nodes.map(node => {
            const caps = typeof node.capabilities === 'string'
              ? JSON.parse(node.capabilities)
              : Array.isArray(node.capabilities) ? node.capabilities : [];
            const totalVRAM = caps.includes('llm_31b') ? 64.0 : caps.includes('llm_code_32b') ? 24.0 : 16.0;
            const isBusy = node.current_status === 'BUSY';
            const activeTask = tasks.find(t => t.node_id === node.id && t.status === 'RUNNING');
            const allocated = isBusy ? totalVRAM * 0.85 : totalVRAM * 0.15;
            const pct = totalVRAM > 0 ? Math.min(100, Math.round((allocated / totalVRAM) * 100)) : 0;
            const r = 24, circ = 2 * Math.PI * r;

            return (
              <div key={node.id} className="node-card text-left">
                <div className="node-card-header">
                  <div>
                    <h4 className="node-card-id">{node.id}</h4>
                    <p className="node-card-url">{node.ollama_url}</p>
                  </div>
                  <span className={`badge badge-${node.current_status.toLowerCase()}`}>
                    {node.current_status}
                  </span>
                </div>

                <div className="vram-gauge-row">
                  <div className="vram-gauge-wrap">
                    <svg className="vram-gauge-svg">
                      <circle cx="30" cy="30" r={r} className="vram-gauge-bg" />
                      <circle cx="30" cy="30" r={r} strokeDasharray={circ} strokeDashoffset={circ - (pct / 100) * circ}
                        className="vram-gauge-arc" />
                    </svg>
                    <span className="vram-gauge-text">{pct}%</span>
                  </div>
                  <div>
                    <span className="vram-info-label block">VRAM Usage</span>
                    <span className="vram-info-val block font-mono">{allocated.toFixed(1)} / {totalVRAM.toFixed(1)} GB</span>
                  </div>
                </div>

                {activeTask && (
                  <div className="card mt-2 p-2 text-left" style={{ background: 'var(--c-input-bg)', borderColor: 'var(--c-card-border)' }}>
                    <span className="text-[10px] text-muted block mb-0.5 uppercase font-bold">Running:</span>
                    <span className="text-[11px] font-mono text-primary font-bold">{activeTask.id.slice(0, 12)}…</span>
                    {activeTask.target_model && <span className="text-[10px] text-gold ml-2">[{activeTask.target_model}]</span>}
                  </div>
                )}

                <div className="node-caps-row mt-3 text-left">
                  <span className="vram-info-label block">Capabilities</span>
                  <div className="node-caps">{caps.map((c: string) => getCapBadge(c))}</div>
                </div>

                <div className="node-footer">
                  <span>Pinged {new Date(node.last_ping).toLocaleTimeString()}</span>
                  <strong>{node.current_status}</strong>
                </div>
              </div>
            );
          }) : (
            <div className="empty-state py-12">
              <Server className="w-8 h-8 opacity-20 mx-auto mb-3" />
              No nodes registered. Run a worker node.
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
