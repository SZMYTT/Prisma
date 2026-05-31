// page_shell.tsx — App shell: fixed sidebar + top header + scrollable main content.
// Drop this at the root of your app. Replace the placeholder nav items and header content.

import React, { useState } from 'react';

interface NavItem {
  id: string;
  label: string;
  icon: React.ReactNode;
}

interface PageShellProps {
  title: string;          // App name shown in the header logo area
  subtitle?: string;      // Small subtitle below the title
  navItems: NavItem[];    // Sidebar navigation links
  activeNav: string;      // Currently active nav id
  onNavChange: (id: string) => void;
  children: React.ReactNode; // Main content area
  headerRight?: React.ReactNode; // Optional right-side header actions
}

export function PageShell({
  title, subtitle, navItems, activeNav, onNavChange, children, headerRight
}: PageShellProps) {
  return (
    <div style={{
      display: 'flex', flexDirection: 'column', height: '100vh', overflow: 'hidden',
    }}>
      {/* Top header — always dark */}
      <header style={{
        height: 54, background: 'var(--c-header)',
        display: 'flex', alignItems: 'center', flexShrink: 0, zIndex: 40,
        borderBottom: '1px solid rgba(255,255,255,0.06)',
      }}>
        <div style={{
          display: 'flex', alignItems: 'center', gap: 10,
          padding: '0 22px', width: 230, flexShrink: 0,
        }}>
          <div>
            <div style={{
              fontFamily: "'Playfair Display', serif",
              fontSize: 17, fontWeight: 600, color: 'var(--c-text-on-dark)',
            }}>{title}</div>
            {subtitle && (
              <div style={{
                fontSize: 10, color: 'var(--c-text-on-dark-m)',
                letterSpacing: '1.5px', textTransform: 'uppercase', marginTop: 1,
              }}>{subtitle}</div>
            )}
          </div>
        </div>
        {headerRight && (
          <div style={{ marginLeft: 'auto', paddingRight: 18, display: 'flex', alignItems: 'center', gap: 10 }}>
            {headerRight}
          </div>
        )}
      </header>

      <div style={{ display: 'flex', flex: 1, overflow: 'hidden' }}>
        {/* Sidebar — always dark */}
        <aside style={{
          width: 230, flexShrink: 0,
          background: 'var(--c-sidebar)',
          display: 'flex', flexDirection: 'column',
          overflowY: 'auto', padding: '10px 0 24px',
          borderRight: '1px solid rgba(255,255,255,0.04)',
        }}>
          <nav style={{ flex: 1 }}>
            {navItems.map(item => (
              <button
                key={item.id}
                onClick={() => onNavChange(item.id)}
                style={{
                  display: 'flex', alignItems: 'center', gap: 10,
                  padding: '9px 18px', width: '100%', textAlign: 'left',
                  fontSize: 13, fontWeight: 500,
                  color: activeNav === item.id ? 'var(--c-text-on-dark)' : 'var(--c-text-on-dark-m)',
                  background: activeNav === item.id ? 'var(--c-active-dark)' : 'transparent',
                  borderLeft: `2px solid ${activeNav === item.id ? 'var(--c-gold)' : 'transparent'}`,
                  border: 'none', cursor: 'pointer',
                  transition: 'background 0.12s, color 0.12s',
                }}
                onMouseEnter={e => {
                  if (activeNav !== item.id) {
                    (e.currentTarget as HTMLElement).style.background = 'var(--c-hover-dark)';
                    (e.currentTarget as HTMLElement).style.color = 'var(--c-text-on-dark)';
                  }
                }}
                onMouseLeave={e => {
                  if (activeNav !== item.id) {
                    (e.currentTarget as HTMLElement).style.background = 'transparent';
                    (e.currentTarget as HTMLElement).style.color = 'var(--c-text-on-dark-m)';
                  }
                }}
              >
                {item.icon}
                <span>{item.label}</span>
              </button>
            ))}
          </nav>
        </aside>

        {/* Main content — scrollable */}
        <main style={{
          flex: 1, overflowY: 'auto',
          padding: '28px 32px',
          background: 'var(--c-canvas)',
        }}>
          {children}
        </main>
      </div>
    </div>
  );
}
