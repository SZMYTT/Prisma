// data_table.tsx — Sortable table with typed columns, badge cells, and an action column.
// Generic over row type T. Pass columns config and rows array.

import React, { useState } from 'react';

export interface Column<T> {
  key: keyof T | string;
  header: string;
  render?: (row: T) => React.ReactNode; // custom cell renderer
  sortable?: boolean;
  width?: string;
}

interface DataTableProps<T extends Record<string, any>> {
  columns: Column<T>[];
  rows: T[];
  onRowClick?: (row: T) => void;
  emptyMessage?: string;
  title?: string;
}

export function DataTable<T extends Record<string, any>>({
  columns, rows, onRowClick, emptyMessage = 'No data found.', title,
}: DataTableProps<T>) {
  const [sortKey, setSortKey]   = useState<string | null>(null);
  const [sortDir, setSortDir]   = useState<'asc' | 'desc'>('asc');

  const handleSort = (key: string) => {
    if (sortKey === key) setSortDir(d => d === 'asc' ? 'desc' : 'asc');
    else { setSortKey(key); setSortDir('asc'); }
  };

  const sorted = sortKey
    ? [...rows].sort((a, b) => {
        const av = a[sortKey] ?? '';
        const bv = b[sortKey] ?? '';
        const cmp = String(av).localeCompare(String(bv), undefined, { numeric: true });
        return sortDir === 'asc' ? cmp : -cmp;
      })
    : rows;

  return (
    <div style={{
      background: 'var(--c-card)', border: '1px solid var(--c-card-border)',
      borderRadius: 12, overflow: 'hidden', boxShadow: 'var(--shadow-card)',
    }}>
      {title && (
        <div style={{
          padding: '13px 20px',
          background: 'rgba(15,25,17,0.03)',
          borderBottom: '1px solid var(--c-card-border)',
          fontSize: 11, fontWeight: 700, textTransform: 'uppercase',
          letterSpacing: '1px', color: 'var(--c-text-muted)',
          display: 'flex', justifyContent: 'space-between', alignItems: 'center',
        }}>
          <span>{title}</span>
          <span style={{ fontSize: 10, color: 'var(--c-text-muted)' }}>{rows.length} rows</span>
        </div>
      )}

      <div style={{ overflowX: 'auto' }}>
        <table style={{ width: '100%', borderCollapse: 'collapse', fontSize: 13 }}>
          <thead>
            <tr>
              {columns.map(col => (
                <th key={String(col.key)}
                  onClick={() => col.sortable && handleSort(String(col.key))}
                  style={{
                    padding: '8px 14px', textAlign: 'left',
                    fontSize: 10, fontWeight: 700, textTransform: 'uppercase',
                    letterSpacing: '0.7px', color: 'var(--c-text-muted)',
                    borderBottom: '1px solid var(--c-card-border)',
                    background: 'rgba(15,25,17,0.04)',
                    width: col.width,
                    cursor: col.sortable ? 'pointer' : 'default',
                    userSelect: 'none',
                    whiteSpace: 'nowrap',
                  }}>
                  {col.header}
                  {col.sortable && sortKey === String(col.key) && (
                    <span style={{ marginLeft: 4 }}>{sortDir === 'asc' ? '↑' : '↓'}</span>
                  )}
                </th>
              ))}
            </tr>
          </thead>
          <tbody>
            {sorted.length > 0 ? sorted.map((row, idx) => (
              <tr key={idx}
                onClick={() => onRowClick?.(row)}
                style={{
                  cursor: onRowClick ? 'pointer' : 'default',
                  transition: 'background 0.1s',
                }}
                onMouseEnter={e => (e.currentTarget as HTMLElement).style.background = 'rgba(45,80,56,0.12)'}
                onMouseLeave={e => (e.currentTarget as HTMLElement).style.background = 'transparent'}
              >
                {columns.map(col => (
                  <td key={String(col.key)} style={{
                    padding: '9px 14px',
                    borderBottom: idx < sorted.length - 1 ? '1px solid var(--c-card-border)' : 'none',
                    color: 'var(--c-text-secondary)',
                    verticalAlign: 'middle',
                  }}>
                    {col.render ? col.render(row) : String(row[col.key as keyof T] ?? '—')}
                  </td>
                ))}
              </tr>
            )) : (
              <tr>
                <td colSpan={columns.length} style={{
                  padding: '40px 20px', textAlign: 'center',
                  color: 'var(--c-text-muted)', fontSize: 13,
                }}>
                  {emptyMessage}
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
    </div>
  );
}

// Example: badge cell renderer
// { key: 'status', header: 'Status', render: (row) => <StatusBadge status={row.status} /> }
