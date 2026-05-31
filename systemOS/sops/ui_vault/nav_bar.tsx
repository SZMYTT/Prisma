// nav_bar.tsx — Horizontal navigation bar for marketing / public-facing pages.
// Logo on left, nav links in centre, optional CTA button on right.

import React, { useState } from 'react';

interface NavLink { label: string; href: string; }

interface NavBarProps {
  logo: string;            // Brand name or <img> src
  logoIsImage?: boolean;
  links: NavLink[];
  ctaLabel?: string;
  onCtaClick?: () => void;
  sticky?: boolean;
}

export function NavBar({ logo, logoIsImage = false, links, ctaLabel, onCtaClick, sticky = true }: NavBarProps) {
  const [menuOpen, setMenuOpen] = useState(false);

  return (
    <nav style={{
      position: sticky ? 'sticky' : 'relative',
      top: 0, zIndex: 50,
      background: 'var(--c-card)',
      borderBottom: '1px solid var(--c-card-border)',
      backdropFilter: 'blur(16px)',
      WebkitBackdropFilter: 'blur(16px)',
    }}>
      <div style={{
        maxWidth: 1200, margin: '0 auto',
        padding: '0 24px', height: 64,
        display: 'flex', alignItems: 'center', justifyContent: 'space-between',
      }}>
        {/* Logo */}
        <a href="/" style={{ textDecoration: 'none' }}>
          {logoIsImage ? (
            <img src={logo} alt="Logo" style={{ height: 36 }} />
          ) : (
            <span style={{
              fontFamily: "'Playfair Display', serif",
              fontSize: 20, fontWeight: 700, color: 'var(--c-text-primary)',
            }}>
              {logo}
            </span>
          )}
        </a>

        {/* Desktop links */}
        <div style={{
          display: 'flex', gap: 8,
          // Hide on mobile — implement CSS media query if needed
        }}>
          {links.map(link => (
            <a key={link.href} href={link.href} style={{
              padding: '8px 14px', borderRadius: 6,
              fontSize: 13, fontWeight: 500,
              color: 'var(--c-text-secondary)', textDecoration: 'none',
              transition: 'background 0.12s, color 0.12s',
            }}
              onMouseEnter={e => {
                (e.currentTarget as HTMLElement).style.background = 'var(--c-input-bg)';
                (e.currentTarget as HTMLElement).style.color = 'var(--c-text-primary)';
              }}
              onMouseLeave={e => {
                (e.currentTarget as HTMLElement).style.background = 'transparent';
                (e.currentTarget as HTMLElement).style.color = 'var(--c-text-secondary)';
              }}
            >
              {link.label}
            </a>
          ))}
        </div>

        {/* CTA */}
        {ctaLabel && (
          <button
            onClick={onCtaClick}
            style={{
              padding: '9px 22px', borderRadius: 8,
              background: 'var(--c-gold-dark)', color: '#fff',
              border: '1px solid var(--c-gold-dark)',
              fontSize: 13, fontWeight: 700, cursor: 'pointer',
              transition: 'all 0.2s',
            }}
            onMouseEnter={e => {
              (e.currentTarget as HTMLElement).style.background = 'var(--c-gold)';
              (e.currentTarget as HTMLElement).style.color = 'var(--c-sidebar)';
            }}
            onMouseLeave={e => {
              (e.currentTarget as HTMLElement).style.background = 'var(--c-gold-dark)';
              (e.currentTarget as HTMLElement).style.color = '#fff';
            }}
          >
            {ctaLabel}
          </button>
        )}
      </div>
    </nav>
  );
}
