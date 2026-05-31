// badge.tsx — Status and category badge chips.
// Use inline for table cells, card headers, or anywhere a small tag is needed.

import React from 'react';

type BadgeVariant =
  | 'pending' | 'running' | 'completed' | 'failed' | 'blocked' | 'locked'
  | 'gold' | 'success' | 'error' | 'info' | 'muted';

interface BadgeProps {
  label: string;
  variant?: BadgeVariant;
  dot?: boolean;   // animated pulse dot on the left
  mono?: boolean;  // monospace font (good for IDs, hardware tags)
}

const variantStyles: Record<BadgeVariant, { bg: string; color: string; border: string }> = {
  pending:   { bg: 'rgba(150,165,150,0.10)', color: 'var(--c-text-muted)',   border: 'rgba(150,165,150,0.15)' },
  locked:    { bg: 'rgba(191,168,128,0.12)', color: 'var(--c-gold)',         border: 'rgba(191,168,128,0.25)' },
  running:   { bg: 'rgba(74,138,90,0.12)',   color: '#72b882',               border: 'rgba(74,138,90,0.30)'  },
  completed: { bg: 'rgba(74,138,90,0.10)',   color: 'var(--c-success)',      border: 'rgba(74,138,90,0.20)'  },
  failed:    { bg: 'rgba(160,68,48,0.12)',   color: 'var(--c-error)',        border: 'rgba(160,68,48,0.25)'  },
  blocked:   { bg: 'rgba(120,90,160,0.10)',  color: '#9b8bc4',               border: 'rgba(120,90,160,0.20)' },
  gold:      { bg: 'rgba(191,168,128,0.12)', color: 'var(--c-gold)',         border: 'rgba(191,168,128,0.25)' },
  success:   { bg: 'rgba(74,138,90,0.10)',   color: 'var(--c-success)',      border: 'rgba(74,138,90,0.20)'  },
  error:     { bg: 'rgba(160,68,48,0.12)',   color: 'var(--c-error)',        border: 'rgba(160,68,48,0.25)'  },
  info:      { bg: 'rgba(42,91,107,0.12)',   color: 'var(--c-info)',         border: 'rgba(42,91,107,0.25)'  },
  muted:     { bg: 'var(--c-input-bg)',      color: 'var(--c-text-muted)',   border: 'var(--c-card-border)'  },
};

export function Badge({ label, variant = 'muted', dot = false, mono = false }: BadgeProps) {
  const s = variantStyles[variant];

  return (
    <span style={{
      display: 'inline-flex', alignItems: 'center', gap: 5,
      fontSize: 10, fontWeight: 700, textTransform: 'uppercase', letterSpacing: '0.8px',
      padding: '3px 10px', borderRadius: 99,
      background: s.bg, color: s.color,
      border: `1px solid ${s.border}`,
      fontFamily: mono ? "'JetBrains Mono', monospace" : 'inherit',
      whiteSpace: 'nowrap',
    }}>
      {dot && (
        <span style={{
          width: 5, height: 5, borderRadius: '50%',
          background: s.color, flexShrink: 0,
          animation: 'pulse 1.5s ease-in-out infinite',
        }} />
      )}
      {label}
    </span>
  );
}

// Add this to your CSS for the dot animation:
// @keyframes pulse { 0%,100% { opacity:1; } 50% { opacity:0.3; } }
