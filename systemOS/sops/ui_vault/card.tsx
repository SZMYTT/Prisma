// card.tsx — Generic content card with optional title, subtitle, and footer slot.

import React from 'react';

interface CardProps {
  title?: string;
  subtitle?: string;
  footer?: React.ReactNode;
  children: React.ReactNode;
  style?: React.CSSProperties;
  hover?: boolean; // enable lift-on-hover
}

export function Card({ title, subtitle, footer, children, style, hover = true }: CardProps) {
  return (
    <div
      style={{
        background: 'var(--c-card)',
        border: '1px solid var(--c-card-border)',
        borderRadius: 12,
        boxShadow: 'var(--shadow-card)',
        backdropFilter: 'blur(12px)',
        transition: hover ? 'all 0.3s cubic-bezier(0.4,0,0.2,1)' : undefined,
        overflow: 'hidden',
        ...style,
      }}
      onMouseEnter={hover ? e => {
        (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-gold)';
        (e.currentTarget as HTMLElement).style.transform = 'translateY(-2px)';
        (e.currentTarget as HTMLElement).style.boxShadow = '0 12px 36px rgba(0,0,0,0.15)';
      } : undefined}
      onMouseLeave={hover ? e => {
        (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-card-border)';
        (e.currentTarget as HTMLElement).style.transform = 'none';
        (e.currentTarget as HTMLElement).style.boxShadow = 'var(--shadow-card)';
      } : undefined}
    >
      {(title || subtitle) && (
        <div style={{
          padding: '18px 22px 14px',
          borderBottom: '1px solid var(--c-card-border)',
        }}>
          {title && (
            <h3 style={{
              fontFamily: "'Playfair Display', serif",
              fontSize: 15, fontWeight: 700,
              color: 'var(--c-text-primary)',
              marginBottom: subtitle ? 4 : 0,
            }}>
              {title}
            </h3>
          )}
          {subtitle && (
            <p style={{ fontSize: 12, color: 'var(--c-text-muted)' }}>{subtitle}</p>
          )}
        </div>
      )}

      <div style={{ padding: '18px 22px' }}>
        {children}
      </div>

      {footer && (
        <div style={{
          padding: '12px 22px',
          borderTop: '1px solid var(--c-card-border)',
          background: 'var(--c-surface-footer)',
        }}>
          {footer}
        </div>
      )}
    </div>
  );
}
