import React from 'react';
import { Hash, Zap } from 'lucide-react';
import type { GridNode, GridTask, LogEntry } from '../types';
import NodeConsole from '../components/NodeConsole';

interface ConsolesTabProps {
  nodes: GridNode[];
  tasks: GridTask[];
  nodeLogs: Record<string, LogEntry[]>;
}

export default function ConsolesTab({ nodes, tasks, nodeLogs }: ConsolesTabProps) {
  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h2 className="page-title">Live Model Consoles</h2>
          <p className="page-subtitle">Real-time output stream per worker node. Task state changes appear via SSE.</p>
        </div>
      </div>

      {nodes.length === 0 && Object.keys(nodeLogs).length === 0 ? (
        <div className="empty-state py-12">No worker nodes registered. Run a worker node.</div>
      ) : (
        <div className="grid grid-cols-1 gap-6">
          {nodes.map(node => {
            const nodeTasks = tasks.filter(t => t.node_id === node.id && t.status === 'COMPLETED' && (t.total_tokens || 0) > 0);
            const nodeTokens = nodeTasks.reduce((a, t) => a + (t.total_tokens || 0), 0);
            const nodeWithTps = nodeTasks.filter(t => (t.tokens_per_sec || 0) > 0);
            const nodeAvgTps = nodeWithTps.length > 0
              ? nodeWithTps.reduce((a, t) => a + t.tokens_per_sec!, 0) / nodeWithTps.length : 0;

            return (
              <div key={node.id} className="space-y-2">
                {nodeTokens > 0 && (
                  <div className="terminal-stats">
                    <span className="terminal-stats-label">Session:</span>
                    <span className="terminal-stats-val gold flex items-center gap-1"><Hash className="w-3 h-3" />{nodeTokens.toLocaleString()} tok</span>
                    <span className="terminal-stats-val success flex items-center gap-1"><Zap className="w-3 h-3" />{nodeAvgTps.toFixed(1)} avg t/s</span>
                    <span className="terminal-stats-label">{nodeTasks.length} completed</span>
                  </div>
                )}
                <NodeConsole nodeId={node.id} logs={nodeLogs[node.id] || []} nodeStatus={node.current_status} tall />
              </div>
            );
          })}

          {Object.entries(nodeLogs)
            .filter(([id]) => !nodes.find(n => n.id === id))
            .map(([nodeId, logs]) => (
              <div key={nodeId} className="space-y-2">
                <div className="terminal-stats">
                  <span className="terminal-stats-label">Disconnected node</span>
                </div>
                <NodeConsole nodeId={nodeId} logs={logs} nodeStatus="OFFLINE" tall />
              </div>
            ))}
        </div>
      )}
    </div>
  );
}
