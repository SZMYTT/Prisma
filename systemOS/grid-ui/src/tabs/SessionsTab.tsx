import React from 'react';
import { RefreshCw } from 'lucide-react';
import type { HermesSession } from '../types';

interface SessionsTabProps {
  hermesSessions: HermesSession[];
  onRefresh: () => void;
}

export default function SessionsTab({ hermesSessions, onRefresh }: SessionsTabProps) {
  return (
    <div className="space-y-4">
      <div className="page-header">
        <div>
          <h2 className="page-title">Hermes Sessions</h2>
          <p className="page-subtitle">Recent conversation history — {hermesSessions.length} sessions on record</p>
        </div>
        <button onClick={onRefresh} className="btn btn-secondary btn-sm btn-icon">
          <RefreshCw className="w-4 h-4" />
        </button>
      </div>

      <div className="card">
        {hermesSessions.length === 0 ? (
          <p className="empty-state py-12">No sessions found. Start a Hermes conversation to see history here.</p>
        ) : (
          <div className="data-table-wrapper">
            <table className="data-table">
              <thead>
                <tr className="table-header">
                  <th className="th-cell">Date</th>
                  <th className="th-cell">First Message</th>
                  <th className="th-cell">Model</th>
                  <th className="th-cell text-right">Messages</th>
                </tr>
              </thead>
              <tbody>
                {hermesSessions.map(session => (
                  <tr key={session.id} className="data-table-row">
                    <td className="td-cell font-mono text-xs text-muted whitespace-nowrap">
                      {session.created_at
                        ? new Date(session.created_at).toLocaleDateString('en-GB', { day: '2-digit', month: 'short', hour: '2-digit', minute: '2-digit' })
                        : session.id.slice(0, 12)}
                    </td>
                    <td className="td-cell text-sm text-primary max-w-md truncate">
                      {session.title || <span className="text-muted italic">untitled</span>}
                    </td>
                    <td className="td-cell">
                      {session.model
                        ? <span className="skill-tool-badge">{session.model.split(':')[0]}</span>
                        : <span className="text-muted text-xs">—</span>}
                    </td>
                    <td className="td-cell text-right font-mono text-xs text-muted">
                      {session.message_count}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </div>
  );
}
