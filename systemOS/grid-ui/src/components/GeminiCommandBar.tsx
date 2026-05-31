import React, { useState, useRef, useEffect } from 'react';
import { Sparkles, ChevronDown, Check } from 'lucide-react';

interface GeminiCommandBarProps {
  onSendToPlanner: (prompt: string, category: string) => void;
  isRefining: boolean;
}

export default function GeminiCommandBar({ onSendToPlanner, isRefining }: GeminiCommandBarProps) {
  const [prompt, setPrompt] = useState('');
  const [isOpen, setIsOpen] = useState(false);
  const [activeScope, setActiveScope] = useState<'health' | 'instagram' | 'system'>('system');
  const dropdownRef = useRef<HTMLDivElement>(null);

  // Close dropdown on outside click
  useEffect(() => {
    function handleOutside(e: MouseEvent) {
      if (dropdownRef.current && !dropdownRef.current.contains(e.target as Node)) {
        setIsOpen(false);
      }
    }
    document.addEventListener('mousedown', handleOutside);
    return () => document.removeEventListener('mousedown', handleOutside);
  }, []);

  const handleKeyDown = (e: React.KeyboardEvent) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      if (prompt.trim() && !isRefining) {
        // Map activeScope to corresponding queue category
        const categoryMap = {
          system: 'hermes_agent',
          health: 'health_pdp',
          instagram: 'web_designer'
        };
        onSendToPlanner(prompt, categoryMap[activeScope]);
        setPrompt('');
      }
    }
  };

  const scopeLabels = {
    system: 'Global Swarm',
    health: 'Health Canvas',
    instagram: 'Instagram Canvas'
  };

  return (
    <div className="w-full max-w-2xl mx-auto font-mono px-4 relative" style={{ zIndex: 100 }}>
      {/* Floating glassmorphic command pill */}
      <div className="relative flex items-center h-11 px-4 rounded-full glass-panel border border-[var(--c-card-border)] shadow-md hover:border-[var(--c-gold)] focus-within:border-[var(--c-gold)] transition-all duration-300 focus-within:shadow-[0_0_20px_rgba(191,168,128,0.12)]">
        
        {/* Scope Selector Button */}
        <div className="relative mr-3" ref={dropdownRef}>
          <button
            onClick={() => setIsOpen(!isOpen)}
            className="flex items-center gap-1.5 px-3 py-1 rounded-full text-[10px] font-bold text-[var(--c-gold-dark)] bg-[var(--c-input-bg)] border border-[var(--c-card-border)] hover:border-[var(--c-gold)] transition-all duration-150"
          >
            <span>{scopeLabels[activeScope]}</span>
            <ChevronDown className={`w-3 h-3 transition-transform duration-200 ${isOpen ? 'rotate-180' : ''}`} />
          </button>

          {/* Scope Dropdown */}
          {isOpen && (
            <div className="absolute left-0 mt-2.5 w-48 rounded-xl glass-panel shadow-xl z-50 py-1.5 border border-[var(--c-card-border)] overflow-hidden text-xs">
              <span className="block px-3 py-1 text-[9px] uppercase font-bold text-muted tracking-wider">Target Canvas</span>
              <div className="mt-1">
                {(['system', 'health', 'instagram'] as const).map(scope => (
                  <button
                    key={scope}
                    onClick={() => { setActiveScope(scope); setIsOpen(false); }}
                    className={`w-full flex items-center justify-between px-3 py-1.5 text-left hover:bg-[var(--c-table-row-hover)] transition-colors ${activeScope === scope ? 'text-[var(--c-gold)] font-bold' : ''}`}
                  >
                    <span>{scopeLabels[scope]}</span>
                    {activeScope === scope && <Check className="w-3.5 h-3.5" />}
                  </button>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* The Prompt Text Area */}
        <textarea
          value={prompt}
          onChange={e => setPrompt(e.target.value)}
          onKeyDown={handleKeyDown}
          placeholder="Ask Gemini to mutate or update canvas..."
          rows={1}
          disabled={isRefining}
          className="flex-1 bg-transparent border-none outline-none resize-none text-[11px] text-[var(--c-text-primary)] placeholder-muted pr-8 focus:ring-0 focus:outline-none"
          style={{ height: '18px', lineHeight: '18px', paddingTop: '0px', paddingBottom: '0px' }}
        />

        {/* Action Sparkles Indicator */}
        <div className="absolute right-3 flex items-center">
          {isRefining ? (
            <div className="w-3.5 h-3.5 rounded-full border border-[var(--c-gold-dark)] border-t-transparent animate-spin"></div>
          ) : (
            <button
              onClick={() => {
                if (prompt.trim()) {
                  const categoryMap = {
                    system: 'hermes_agent',
                    health: 'health_pdp',
                    instagram: 'web_designer'
                  };
                  onSendToPlanner(prompt, categoryMap[activeScope]);
                  setPrompt('');
                }
              }}
              className="text-muted hover:text-[var(--c-gold)] transition-colors"
              title="Submit Prompt"
            >
              <Sparkles className="w-3.5 h-3.5" />
            </button>
          )}
        </div>
      </div>
    </div>
  );
}
