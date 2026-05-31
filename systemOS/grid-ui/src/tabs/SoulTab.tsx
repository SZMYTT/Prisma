import React from 'react';
import { RefreshCw } from 'lucide-react';

interface SoulTabProps {
  soulContent: string;
  setSoulContent: (v: string) => void;
  soulPath: string;
  soulStatus: string | null;
  isSavingSoul: boolean;
  onSave: () => void;
}

export default function SoulTab({ soulContent, setSoulContent, soulPath, soulStatus, isSavingSoul, onSave }: SoulTabProps) {
  return (
    <div className="space-y-6 text-left font-mono">
      <div className="page-header">
        <div>
          <h2 className="page-title">Agent Soul Editor</h2>
          <p className="page-subtitle">Tune the core personality, guidelines, and behavioral specs of your Hermes Swarm Agent (SOUL.md).</p>
        </div>
      </div>

      <div className="card p-6 flex flex-col h-[calc(100vh-16rem)]">
        <div className="flex justify-between items-center mb-4 flex-shrink-0">
          <div>
            {soulPath && <span className="text-[10px] text-success block">Active Path: {soulPath}</span>}
          </div>
          <div className="flex items-center gap-3 font-mono">
            {soulStatus && <span className="text-xs text-muted animate-pulse">{soulStatus}</span>}
            <button onClick={onSave} disabled={isSavingSoul} className="btn btn-primary py-2 flex items-center gap-2">
              <RefreshCw className={`w-3.5 h-3.5 ${isSavingSoul ? 'animate-spin' : ''}`} />
              Compile & Save
            </button>
          </div>
        </div>

        <div className="flex-1 flex flex-col min-h-0 border border-[var(--c-card-border)] rounded-lg overflow-hidden bg-[var(--c-input-bg)]">
          <textarea
            value={soulContent}
            onChange={e => setSoulContent(e.target.value)}
            placeholder="# Hermes Agent Soul Profile..."
            className="w-full h-full p-4 bg-[var(--c-input-bg)] text-[var(--c-text-secondary)] font-mono text-xs focus:outline-none resize-none leading-relaxed overflow-y-auto"
          />
        </div>
      </div>
    </div>
  );
}
