import React from 'react';
import { RefreshCw, Search, BookMarked } from 'lucide-react';
import type { HermesSkill } from '../types';

interface SkillsTabProps {
  hermesSkills: HermesSkill[];
  selectedSkill: HermesSkill | null;
  skillSearch: string;
  setSkillSearch: (v: string) => void;
  skillBody: string;
  onRefresh: () => void;
  onSelectSkill: (skill: HermesSkill) => void;
}

export default function SkillsTab({
  hermesSkills, selectedSkill, skillSearch, setSkillSearch,
  skillBody, onRefresh, onSelectSkill,
}: SkillsTabProps) {
  const filtered = hermesSkills.filter(s =>
    !skillSearch ||
    s.name.toLowerCase().includes(skillSearch.toLowerCase()) ||
    s.description.toLowerCase().includes(skillSearch.toLowerCase()) ||
    s.category.toLowerCase().includes(skillSearch.toLowerCase())
  );

  return (
    <div className="space-y-4">
      <div className="page-header">
        <div>
          <h2 className="page-title">Hermes Skills</h2>
          <p className="page-subtitle">{hermesSkills.length} skills installed — context injected when invoked with /<span>skill-name</span></p>
        </div>
        <button onClick={onRefresh} className="btn btn-secondary btn-sm btn-icon">
          <RefreshCw className="w-4 h-4" />
        </button>
      </div>

      <div className="flex gap-4" style={{ height: '70vh' }}>
        {/* Left: skill list */}
        <div className="card flex flex-col" style={{ width: '340px', minWidth: '280px', overflow: 'hidden' }}>
          <div className="p-3 border-b border-[var(--c-card-border)]">
            <div className="relative">
              <Search className="absolute left-2.5 top-2.5 w-3.5 h-3.5 text-muted" />
              <input
                className="form-input pl-8 text-xs"
                placeholder="Search skills…"
                value={skillSearch}
                onChange={e => setSkillSearch(e.target.value)}
              />
            </div>
          </div>
          <div className="skill-list-scroll flex-1 overflow-y-auto">
            {hermesSkills.length === 0 ? (
              <p className="empty-state py-8 text-xs">Loading skills…</p>
            ) : filtered.length === 0 ? (
              <p className="empty-state py-8 text-xs">No skills match "{skillSearch}"</p>
            ) : filtered.map(skill => (
              <button
                key={skill.name}
                onClick={() => onSelectSkill(skill)}
                className={`skill-list-item w-full text-left ${selectedSkill?.name === skill.name ? 'active' : ''}`}
              >
                <div className="flex items-start justify-between gap-2">
                  <span className="skill-list-name">{skill.name}</span>
                  {skill.category && <span className="skill-category-badge">{skill.category}</span>}
                </div>
                {skill.description && <p className="skill-list-desc">{skill.description}</p>}
                {skill.tools.length > 0 && (
                  <div className="flex flex-wrap gap-1 mt-1">
                    {skill.tools.slice(0, 4).map(t => (
                      <span key={t} className="skill-tool-badge">{t}</span>
                    ))}
                    {skill.tools.length > 4 && <span className="skill-tool-badge">+{skill.tools.length - 4}</span>}
                  </div>
                )}
              </button>
            ))}
          </div>
        </div>

        {/* Right: skill preview */}
        <div className="card flex-1 flex flex-col overflow-hidden">
          {selectedSkill ? (
            <>
              <div className="p-4 border-b border-[var(--c-card-border)]">
                <div className="flex items-center gap-2 mb-1">
                  <BookMarked className="w-4 h-4 text-[var(--c-gold)]" />
                  <span className="font-mono font-bold text-sm text-primary">/{selectedSkill.name}</span>
                  {selectedSkill.category && <span className="skill-category-badge">{selectedSkill.category}</span>}
                </div>
                <p className="text-xs text-muted">{selectedSkill.description}</p>
                <div className="flex flex-wrap gap-1 mt-2">
                  {selectedSkill.platforms.map(p => (
                    <span key={p} className="badge badge-info text-xs">{p}</span>
                  ))}
                  {selectedSkill.tools.map(t => (
                    <span key={t} className="skill-tool-badge">{t}</span>
                  ))}
                </div>
              </div>
              <div className="flex-1 overflow-y-auto p-4">
                {skillBody ? (
                  <pre className="skill-body-pre">{skillBody}</pre>
                ) : (
                  <p className="text-xs text-muted">Loading…</p>
                )}
              </div>
              <div className="p-3 border-t border-[var(--c-card-border)] text-xs text-muted font-mono truncate">
                {selectedSkill.file_path}
              </div>
            </>
          ) : (
            <div className="flex-1 flex flex-col items-center justify-center gap-3 text-muted">
              <BookMarked className="w-10 h-10 opacity-30" />
              <p className="text-xs">Select a skill to preview its content</p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
