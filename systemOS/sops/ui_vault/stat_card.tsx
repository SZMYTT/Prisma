// stat_card.tsx — Metric display card with label, large value, unit, and optional trend.
// Use in a CSS grid row for side-by-side stats on overview/dashboard pages.

import React from 'react';

type TrendDir = 'up' | 'down' | 'flat';

interface StatCardProps {
  label: string;        // e.g. "Total Orders"
  value: string | number;
  unit?: string;        // e.g. "items" or "£"
  trend?: TrendDir;     // shows a coloured arrow badge
  trendLabel?: string;  // e.g. "+12% this week"
  accent?: 'gold' | 'success' | 'error' | 'default';
}

const accentColour: Record<string, string> = {
  gold:    'var(--c-gold)',
  success: 'var(--c-success)',
  error:   'var(--c-error)',
  default: 'var(--c-text-primary)',
};

const trendColour: Record<TrendDir, string> = {
  up:   'var(--c-success)',
  down: 'var(--c-error)',
  flat: 'var(--c-text-muted)',
};

const trendSymbol: Record<TrendDir, string> = { up: '↑', down: '↓', flat: '→' };

export function StatCard({ label, value, unit, trend, trendLabel, accent = 'default' }: StatCardProps) {
  return (
    <div style={{
      background: 'var(--c-card)',
      border: '1px solid var(--c-card-border)',
      borderRadius: 12,
      padding: '18px 20px',
      boxShadow: 'var(--shadow-card)',
      transition: 'all 0.3s cubic-bezier(0.4,0,0.2,1)',
    }}
      onMouseEnter={e => {
        (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-gold)';
        (e.currentTarget as HTMLElement).style.transform = 'translateY(-2px)';
      }}
      onMouseLeave={e => {
        (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-card-border)';
        (e.currentTarget as HTMLElement).style.transform = 'none';
      }}
    >
      <div style={{
        fontSize: 10, fontWeight: 700, textTransform: 'uppercase',
        letterSpacing: '1px', color: 'var(--c-text-muted)', marginBottom: 8,
      }}>
        {label}
      </div>

      <div style={{ display: 'flex', alignItems: 'baseline', gap: 6 }}>
        <span style={{
          fontFamily: "'Playfair Display', serif",
          fontSize: 30, fontWeight: 700, lineHeight: 1,
          color: accentColour[accent],
        }}>
          {value}
        </span>
        {unit && (
          <span style={{ fontSize: 12, color: 'var(--c-text-muted)', fontWeight: 400 }}>
            {unit}
          </span>
        )}
      </div>

      {trend && trendLabel && (
        <div style={{
          marginTop: 10, display: 'flex', alignItems: 'center', gap: 5,
          fontSize: 11, color: trendColour[trend], fontWeight: 600,
        }}>
          <span>{trendSymbol[trend]}</span>
          <span>{trendLabel}</span>
        </div>
      )}
    </div>
  );
}

// Example usage — four cards in a responsive grid:
//
// <div style={{ display: 'grid', gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))', gap: 16 }}>
//   <StatCard label="Revenue"     value="£14,200" accent="gold"    trend="up"   trendLabel="+8% this week" />
//   <StatCard label="Orders"      value={342}      unit="orders"   accent="success" />
//   <StatCard label="Avg Latency" value="1.4"      unit="s"        accent="default" />
//   <StatCard label="Errors"      value={3}        accent="error"  trend="down" trendLabel="-2 today" />
// </div>
