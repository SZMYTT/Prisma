import React from 'react';
import { RefreshCw, Package } from 'lucide-react';
import type { HermesPlugin } from '../types';

interface HermesPluginsTabProps {
  hermesPlugins: HermesPlugin[];
  onRefresh: () => void;
}

export default function HermesPluginsTab({ hermesPlugins, onRefresh }: HermesPluginsTabProps) {
  return (
    <div className="space-y-4">
      <div className="page-header">
        <div>
          <h2 className="page-title">Hermes Plugins</h2>
          <p className="page-subtitle">{hermesPlugins.length} plugins — user plugins override bundled; run <code>hermes reload-plugins</code> after changes</p>
        </div>
        <button onClick={onRefresh} className="btn btn-secondary btn-sm btn-icon">
          <RefreshCw className="w-4 h-4" />
        </button>
      </div>

      {hermesPlugins.length === 0 ? (
        <p className="empty-state py-12">Loading plugins…</p>
      ) : (
        <div className="plugin-grid">
          {hermesPlugins.map(plugin => (
            <div key={plugin.name} className="plugin-card card">
              <div className="flex items-start justify-between gap-2 mb-2">
                <div className="flex items-center gap-2">
                  <Package className="w-4 h-4 text-[var(--c-gold)]" />
                  <span className="font-mono font-bold text-sm text-primary">{plugin.name}</span>
                </div>
                <div className="flex items-center gap-1.5">
                  {plugin.version && <span className="badge badge-muted text-xs">v{plugin.version}</span>}
                  <span className={`plugin-kind-badge plugin-kind-${plugin.kind}`}>{plugin.kind}</span>
                </div>
              </div>
              {plugin.description && (
                <p className="text-xs text-muted leading-relaxed mb-2">{plugin.description}</p>
              )}
              {plugin.provides_tools.length > 0 && (
                <div className="flex flex-wrap gap-1 mt-2">
                  {plugin.provides_tools.map(t => (
                    <span key={t} className="skill-tool-badge">{t}</span>
                  ))}
                </div>
              )}
              {plugin.author && (
                <p className="text-xs text-muted mt-2 opacity-60">{plugin.author}</p>
              )}
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
