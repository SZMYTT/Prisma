import React, { useRef, useEffect } from 'react';
import { TerminalSquare } from 'lucide-react';
import type { LogEntry } from '../types';

interface NodeConsoleProps {
  nodeId: string;
  logs: LogEntry[];
  nodeStatus: string;
  tall?: boolean;
}

export default function NodeConsole({ nodeId, logs, nodeStatus, tall = false }: NodeConsoleProps) {
  const scrollRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (scrollRef.current) scrollRef.current.scrollTop = scrollRef.current.scrollHeight;
  }, [logs]);

  const levelColorClass = (level: LogEntry['level']) =>
    level === 'SUCCESS' ? 't-success' :
    level === 'WARNING' ? 't-warning' :
    level === 'ERROR'   ? 't-error' : 't-info';

  return (
    <div className="terminal-panel">
      <div className="terminal-header">
        <div className="flex items-center gap-2">
          <TerminalSquare className="terminal-icon" />
          <span className="terminal-title">{nodeId}</span>
        </div>
        <span className={`terminal-status terminal-status-${nodeStatus.toLowerCase()}`}>● {nodeStatus}</span>
      </div>
      <div ref={scrollRef} className={`terminal-body ${tall ? 'terminal-body-lg' : 'terminal-body-sm'} space-y-0.5`}>
        {logs.length === 0 ? (
          <div className="terminal-idle">
            <span className="terminal-prompt">$</span>
            <span>Waiting for worker to connect...</span>
            <span className="terminal-cursor">▊</span>
          </div>
        ) : (
          <>
            {logs.map((log, idx) => (
              <div key={idx} className="terminal-line">
                <span className="terminal-time">{log.timestamp}</span>
                <span className={`${levelColorClass(log.level)} cm break-all`}>{log.text}</span>
              </div>
            ))}
            <div className="terminal-idle">
              <span className="terminal-prompt">$</span>
              <span className="terminal-cursor">▊</span>
            </div>
          </>
        )}
      </div>
    </div>
  );
}
