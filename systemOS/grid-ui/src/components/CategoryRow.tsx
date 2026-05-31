import React, { useState } from 'react';
import type { CategorySetting } from '../types';

interface CategoryRowProps {
  cat: CategorySetting;
  onSave: (category: string, systemPrompt: string, affinityHardware: string, maxRetries: number) => void;
}

const hardwareOptions = ['llm_31b', 'llm_26b', 'llm_code_32b', 'llm_8b', 'gpu_diffusion', 'cpu_only'];

export default function CategoryRow({ cat, onSave }: CategoryRowProps) {
  const [systemPrompt, setSystemPrompt] = useState(cat.system_prompt);
  const [affinity, setAffinity] = useState(cat.affinity_hardware);
  const [retries, setRetries] = useState(cat.max_retries);
  const [isEditing, setIsEditing] = useState(false);

  return (
    <div className="category-row text-left font-mono">
      <div className="category-row-header">
        <div className="flex items-center gap-2">
          <span className="category-dot"></span>
          <span className="category-name">{cat.category}</span>
        </div>
        <div className="flex items-center gap-2">
          {isEditing ? (
            <>
              <button
                onClick={() => { onSave(cat.category, systemPrompt, affinity, retries); setIsEditing(false); }}
                className="btn btn-primary btn-sm"
              >Save</button>
              <button
                onClick={() => { setSystemPrompt(cat.system_prompt); setAffinity(cat.affinity_hardware); setRetries(cat.max_retries); setIsEditing(false); }}
                className="btn btn-secondary btn-sm"
              >Cancel</button>
            </>
          ) : (
            <button onClick={() => setIsEditing(true)} className="btn btn-secondary btn-sm">Configure</button>
          )}
        </div>
      </div>

      <div className="category-meta-grid">
        <div>
          <span className="category-meta-label block">Hardware Affinity:</span>
          {isEditing ? (
            <select value={affinity} onChange={e => setAffinity(e.target.value)} className="form-select text-xs font-mono h-30 mt-1">
              {hardwareOptions.map(h => <option key={h} value={h}>{h}</option>)}
            </select>
          ) : (
            <span className="badge badge-hw mt-1 inline-block">{cat.affinity_hardware}</span>
          )}
        </div>
        <div>
          <span className="category-meta-label block">Max Retries:</span>
          {isEditing ? (
            <select value={retries} onChange={e => setRetries(parseInt(e.target.value))} className="form-select text-xs font-mono h-30 mt-1">
              {[1,2,3,4,5].map(r => <option key={r} value={r}>{r}</option>)}
            </select>
          ) : (
            <span className="category-meta-val mt-1 inline-block font-bold">{cat.max_retries} attempts</span>
          )}
        </div>
        <div>
          <span className="category-meta-label block">Last Configured:</span>
          <span className="category-meta-val mt-1 inline-block">
            {cat.updated_at ? new Date(cat.updated_at).toLocaleString() : 'Default'}
          </span>
        </div>
      </div>

      <div className="text-xs">
        <span className="category-meta-label block">System Prompt:</span>
        {isEditing ? (
          <textarea
            value={systemPrompt}
            onChange={e => setSystemPrompt(e.target.value)}
            className="form-textarea w-full h-24 text-[11px] font-mono mt-1"
          />
        ) : (
          <pre className="code-block mt-1">{cat.system_prompt}</pre>
        )}
      </div>
    </div>
  );
}
