// hero_section.tsx — Marketing hero: headline, subtitle, two CTA buttons, optional image.
// Place at the top of a landing page. Works standalone — no sidebar required.

import React from 'react';

interface HeroSectionProps {
  headline: string;        // Big bold headline
  subheadline: string;     // Supporting sentence
  primaryCta: {
    label: string;
    onClick: () => void;
  };
  secondaryCta?: {
    label: string;
    onClick: () => void;
  };
  imageSrc?: string;       // Optional right-side image URL
  imageAlt?: string;
  tag?: string;            // Small badge above headline, e.g. "New — v2.0"
}

export function HeroSection({
  headline, subheadline, primaryCta, secondaryCta, imageSrc, imageAlt, tag,
}: HeroSectionProps) {
  return (
    <section style={{
      display: 'grid',
      gridTemplateColumns: imageSrc ? '1fr 1fr' : '1fr',
      gap: 48, alignItems: 'center',
      padding: '80px 48px',
      maxWidth: 1200, margin: '0 auto',
    }}>
      {/* Text column */}
      <div>
        {tag && (
          <span style={{
            display: 'inline-block',
            fontSize: 11, fontWeight: 700, textTransform: 'uppercase', letterSpacing: '1px',
            color: 'var(--c-gold)', background: 'rgba(191,168,128,0.12)',
            border: '1px solid rgba(191,168,128,0.25)',
            padding: '4px 12px', borderRadius: 99, marginBottom: 20,
          }}>
            {tag}
          </span>
        )}

        <h1 style={{
          fontFamily: "'Playfair Display', serif",
          fontSize: 'clamp(36px, 5vw, 60px)',
          fontWeight: 700, lineHeight: 1.1,
          color: 'var(--c-text-primary)',
          marginBottom: 20,
        }}>
          {headline}
        </h1>

        <p style={{
          fontSize: 17, lineHeight: 1.7,
          color: 'var(--c-text-muted)',
          marginBottom: 36,
          maxWidth: 520,
        }}>
          {subheadline}
        </p>

        <div style={{ display: 'flex', gap: 14, flexWrap: 'wrap' }}>
          {/* Primary CTA */}
          <button
            onClick={primaryCta.onClick}
            style={{
              padding: '14px 32px', borderRadius: 8,
              background: 'var(--c-gold-dark)', color: '#fff',
              border: '1px solid var(--c-gold-dark)',
              fontSize: 14, fontWeight: 700, cursor: 'pointer',
              transition: 'all 0.2s',
            }}
            onMouseEnter={e => {
              (e.currentTarget as HTMLElement).style.background = 'var(--c-gold)';
              (e.currentTarget as HTMLElement).style.color = 'var(--c-sidebar)';
              (e.currentTarget as HTMLElement).style.transform = 'translateY(-1px)';
            }}
            onMouseLeave={e => {
              (e.currentTarget as HTMLElement).style.background = 'var(--c-gold-dark)';
              (e.currentTarget as HTMLElement).style.color = '#fff';
              (e.currentTarget as HTMLElement).style.transform = 'none';
            }}
          >
            {primaryCta.label}
          </button>

          {/* Secondary CTA */}
          {secondaryCta && (
            <button
              onClick={secondaryCta.onClick}
              style={{
                padding: '14px 32px', borderRadius: 8,
                background: 'transparent', color: 'var(--c-text-secondary)',
                border: '1px solid var(--c-card-border)',
                fontSize: 14, fontWeight: 600, cursor: 'pointer',
                transition: 'all 0.2s',
              }}
              onMouseEnter={e => {
                (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-gold)';
                (e.currentTarget as HTMLElement).style.color = 'var(--c-text-primary)';
              }}
              onMouseLeave={e => {
                (e.currentTarget as HTMLElement).style.borderColor = 'var(--c-card-border)';
                (e.currentTarget as HTMLElement).style.color = 'var(--c-text-secondary)';
              }}
            >
              {secondaryCta.label}
            </button>
          )}
        </div>
      </div>

      {/* Optional image column */}
      {imageSrc && (
        <div style={{
          borderRadius: 16, overflow: 'hidden',
          border: '1px solid var(--c-card-border)',
          boxShadow: '0 24px 60px rgba(35,50,40,0.12)',
        }}>
          <img src={imageSrc} alt={imageAlt || headline} style={{ width: '100%', display: 'block' }} />
        </div>
      )}
    </section>
  );
}
