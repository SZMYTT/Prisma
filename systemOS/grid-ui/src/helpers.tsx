import React from 'react';
import {
  FolderOpen, BookOpen, Edit3, Terminal, Zap,
} from 'lucide-react';

export function getStatusBadge(status: string) {
  const cls: Record<string, string> = {
    PENDING:   'badge badge-pending',
    LOCKED:    'badge badge-locked',
    RUNNING:   'badge badge-running',
    COMPLETED: 'badge badge-completed',
    FAILED:    'badge badge-failed',
    BLOCKED:   'badge badge-blocked',
  };
  return <span className={cls[status] || cls.PENDING}>{status}</span>;
}

export function getCapBadge(cap: string) {
  return (
    <span key={cap} className="badge badge-hw">
      {cap}
    </span>
  );
}

export function getTaskSkills(results: unknown): string[] {
  try {
    const r = typeof results === 'string' ? JSON.parse(results) : results as Record<string, unknown>;
    if (Array.isArray((r as { agent_logs?: unknown[] })?.agent_logs)) {
      return Array.from(
        new Set(
          ((r as { agent_logs: { action?: string }[] }).agent_logs)
            .map(log => log.action)
            .filter(Boolean) as string[]
        )
      );
    }
  } catch {}
  return [];
}

export function getStepIcon(action: string) {
  const act = (action || '').toLowerCase();
  if (act.includes('dir') || act.includes('list'))
    return <FolderOpen className="w-3.5 h-3.5 text-[var(--c-success)]" />;
  if (act.includes('read') || act.includes('view') || act.includes('soul') || act.includes('spec'))
    return <BookOpen className="w-3.5 h-3.5 text-[var(--c-gold)]" />;
  if (act.includes('write') || act.includes('replace') || act.includes('edit') || act.includes('modify'))
    return <Edit3 className="w-3.5 h-3.5 text-[var(--c-success)]" />;
  if (act.includes('cmd') || act.includes('command') || act.includes('run') || act.includes('npm') || act.includes('python'))
    return <Terminal className="w-3.5 h-3.5 text-[var(--c-error)]" />;
  return <Zap className="w-3.5 h-3.5 text-[var(--c-text-muted)]" />;
}
