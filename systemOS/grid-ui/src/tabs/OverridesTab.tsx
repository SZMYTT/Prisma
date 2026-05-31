import React from 'react';
import { AlertTriangle, Layers, Sliders } from 'lucide-react';
import type { QueueDepth } from '../types';
import { getCapBadge } from '../helpers';

interface OverridesTabProps {
  queueDepths: QueueDepth[];
  hubUrl: string;
}

export default function OverridesTab({ queueDepths, hubUrl }: OverridesTabProps) {
  const handleBurstOverride = async () => {
    if (!confirm('Trigger GLOBAL BATCH OVERRIDE?')) return;
    try {
      const res = await fetch(`${hubUrl}/api/override/burst`, { method: 'POST' });
      if (res.ok) {
        alert('GLOBAL_BATCH_OVERRIDE successfully broadcast to override_channel.');
      } else {
        alert('Failed to trigger override on hub.');
      }
    } catch {
      alert('Connection error triggering override.');
    }
  };

  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h2 className="page-title">Manual Overrides</h2>
          <p className="page-subtitle">Emergency cluster coordinates and manual queue controls.</p>
        </div>
      </div>

      <div className="grid grid-cols-1 md:grid-cols-2 gap-6">
        <div className="card text-left space-y-4">
          <div className="flex-center gap-sm">
            <Sliders className="terminal-icon" />
            <h4 className="card-title mb-0">VRAM Preemption</h4>
          </div>
          <p className="text-xs text-muted leading-relaxed">
            Broadcasts <code className="text-success">GLOBAL_BATCH_OVERRIDE</code> — active workers
            suspend LLM tasks, save checkpoints, unload VRAM, and flush the diffusion queue.
          </p>
          <button
            onClick={handleBurstOverride}
            className="btn btn-danger btn-full py-4 font-bold text-xs tracking-wider uppercase"
          >
            <AlertTriangle className="w-4 h-4 animate-bounce" />
            TRIGGER BURST MODE
          </button>
        </div>

        <div className="card text-left space-y-4">
          <div className="flex-center gap-sm">
            <Layers className="terminal-icon" />
            <h4 className="card-title mb-0">Queue Backlogs</h4>
          </div>
          <div className="space-y-3">
            {queueDepths.length > 0 ? queueDepths.map(d => (
              <div key={d.hardware_req + d.status} className="flex-between text-xs font-mono border-b border-[var(--c-card-border)] pb-2">
                {getCapBadge(d.hardware_req)}
                <span className="text-muted font-bold">{d.status}: <strong className="text-primary ml-2">{d.count}</strong></span>
              </div>
            )) : <p className="empty-state py-6">No backlogs.</p>}
          </div>
        </div>
      </div>
    </div>
  );
}
