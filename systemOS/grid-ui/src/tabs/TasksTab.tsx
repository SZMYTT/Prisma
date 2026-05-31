import React from 'react';
import { X, RefreshCw, ArrowUp } from 'lucide-react';
import type { GridTask } from '../types';
import { getStatusBadge, getCapBadge, getTaskSkills } from '../helpers';

interface TasksTabProps {
  tasks: GridTask[];
  setSelectedTask: (task: GridTask) => void;
  onKill: (id: string) => void;
  onRequeue: (id: string) => void;
  onBump: (id: string) => void;
}

export default function TasksTab({ tasks, setSelectedTask, onKill, onRequeue, onBump }: TasksTabProps) {
  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h2 className="page-title">Task Queue Ledger</h2>
          <p className="page-subtitle">Distributed database log displaying all pending, running, and completed tasks.</p>
        </div>
      </div>

      <div className="card table-card text-left font-mono">
        <div className="table-header">
          <span className="table-title">Task Ledger</span>
          <span className="text-muted text-[10px]">{tasks.length} active tasks</span>
        </div>
        <table className="data-table">
          <thead>
            <tr>
              {['ID','Project','Category','Status','Pri','Hardware','Skills','Speed','Tokens','Duration',''].map(h => (
                <th key={h}>{h}</th>
              ))}
            </tr>
          </thead>
          <tbody>
            {tasks.length > 0 ? tasks.map(task => (
              <tr key={task.id} onClick={() => setSelectedTask(task)}>
                <td className="cell-id">{task.id.slice(0, 8)}</td>
                <td className="cell-name">{task.project_name || 'SystemOS'}</td>
                <td className="cell-muted capitalize">{task.project_category || 'reasoning'}</td>
                <td>{getStatusBadge(task.status)}</td>
                <td className="cell-muted">{task.priority}</td>
                <td>{getCapBadge(task.hardware_req)}</td>
                <td>
                  <div className="flex flex-wrap gap-1">
                    {getTaskSkills(task.results).map(skill => (
                      <span key={skill} className="badge badge-hw flex items-center gap-1">
                        <span className="w-1 h-1 rounded-full bg-[var(--c-success)] animate-pulse"></span>
                        {skill}
                      </span>
                    ))}
                    {getTaskSkills(task.results).length === 0 && <span className="cell-muted">—</span>}
                  </div>
                </td>
                <td className="cell-speed">
                  {task.status === 'RUNNING' ? 'Live…' : (task.tokens_per_sec || 0) > 0 ? `${task.tokens_per_sec!.toFixed(1)} t/s` : '—'}
                </td>
                <td className="cell-tokens">
                  {(task.total_tokens || 0) > 0 ? task.total_tokens!.toLocaleString() : '—'}
                </td>
                <td className="cell-muted">
                  {(task.duration_ms || 0) > 0 ? `${(task.duration_ms! / 1000).toFixed(1)}s` : '—'}
                </td>
                <td onClick={e => e.stopPropagation()}>
                  <div className="flex gap-1.5 justify-end">
                    {(task.status === 'PENDING' || task.status === 'RUNNING' || task.status === 'LOCKED') && (
                      <button onClick={() => onKill(task.id)} className="btn btn-danger btn-sm" title="Kill Task">
                        <X className="w-3.5 h-3.5" />
                      </button>
                    )}
                    {(task.status === 'FAILED' || task.status === 'BLOCKED') && (
                      <button onClick={() => onRequeue(task.id)} className="btn btn-secondary btn-sm" title="Requeue Task">
                        <RefreshCw className="w-3.5 h-3.5" />
                      </button>
                    )}
                    {task.status === 'PENDING' && (
                      <button onClick={() => onBump(task.id)} className="btn btn-secondary btn-sm" title="Bump +10">
                        <ArrowUp className="w-3.5 h-3.5" />
                      </button>
                    )}
                  </div>
                </td>
              </tr>
            )) : (
              <tr><td colSpan={11} className="empty-state py-12">Queue is empty.</td></tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}
