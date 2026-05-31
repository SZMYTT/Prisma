import React from 'react';
import { RefreshCw, Plus, Trash2, Sparkles, Wand2, Map } from 'lucide-react';
import type { Plan, PlanPhase, Project } from '../types';

interface PlanDevTabProps {
  plans: Plan[];
  activePlan: Plan | null;
  setActivePlan: (plan: Plan | null) => void;
  planNewPrompt: string;
  setPlanNewPrompt: (v: string) => void;
  isAnalyzing: boolean;
  isGenerating: boolean;
  enhancingPhaseId: string | null;
  isQueuingPlan: boolean;
  planQueueStatus: string | null;
  projects: Project[];
  selectedProjectId: string;
  setSelectedProjectId: (id: string) => void;
  onFetchPlans: () => void;
  onAnalyze: () => void;
  onGenerate: () => void;
  onEnhancePhase: (phaseId: string) => void;
  onQueuePlan: () => void;
  onDeletePlan: (planId: string) => void;
  onUpdatePhase: (phaseId: string, updates: Partial<PlanPhase>) => void;
  onMovePhase: (idx: number, dir: -1 | 1) => void;
  onDeletePhase: (phaseId: string) => void;
  onAddPhase: () => void;
  onNavigateToTasks: () => void;
}

const STAGE_ORDER = ['drafting', 'questioning', 'planned', 'reviewing', 'queued'];
const STAGE_LABELS = ['Define', 'Clarify', 'Plan', 'Queue'];
const STAGE_KEYS = ['drafting', 'questioning', 'planned', 'queued'] as const;

export default function PlanDevTab({
  plans, activePlan, setActivePlan,
  planNewPrompt, setPlanNewPrompt,
  isAnalyzing, isGenerating, enhancingPhaseId, isQueuingPlan, planQueueStatus,
  projects, selectedProjectId, setSelectedProjectId,
  onFetchPlans, onAnalyze, onGenerate, onEnhancePhase, onQueuePlan, onDeletePlan,
  onUpdatePhase, onMovePhase, onDeletePhase, onAddPhase, onNavigateToTasks,
}: PlanDevTabProps) {
  const curStatusIdx = activePlan ? STAGE_ORDER.indexOf(activePlan.status) : -1;

  return (
    <div className="space-y-4 text-left font-mono">
      <div className="page-header">
        <div>
          <h2 className="page-title">Plan Dev</h2>
          <p className="page-subtitle">AI-assisted implementation planning: analyze → clarify → generate phases → queue to Grid.</p>
        </div>
        <button onClick={onFetchPlans} className="btn btn-secondary btn-sm btn-icon">
          <RefreshCw className="w-4 h-4" />
        </button>
      </div>

      <div className="plan-dev-layout">
        {/* ── Saved plans list ── */}
        <div className="plan-list-panel">
          <button
            onClick={() => { setActivePlan(null); setPlanNewPrompt(''); }}
            className="btn btn-primary btn-sm btn-full flex items-center gap-1.5"
          >
            <Plus className="w-3.5 h-3.5" /> New Plan
          </button>
          {plans.length === 0 && <p className="text-center text-muted text-xs py-4">No plans yet</p>}
          {plans.map(plan => (
            <div
              key={plan.id}
              className={`plan-list-item ${activePlan?.id === plan.id ? 'active' : ''}`}
              onClick={() => setActivePlan(plan)}
            >
              <div className="flex items-start justify-between gap-1">
                <div className="plan-list-title">{plan.title || plan.raw_prompt.slice(0, 70)}</div>
                <button
                  onClick={e => { e.stopPropagation(); onDeletePlan(plan.id); }}
                  className="flex-shrink-0 text-muted hover:text-red-400 transition-colors mt-0.5"
                >
                  <Trash2 className="w-3 h-3" />
                </button>
              </div>
              <div className="flex items-center gap-2 mt-1">
                <span className={`plan-status-badge plan-status-${plan.status}`}>{plan.status}</span>
                <span className="plan-list-meta">{new Date(plan.updated_at).toLocaleDateString()}</span>
              </div>
            </div>
          ))}
        </div>

        {/* ── Wizard panel ── */}
        <div className="plan-wizard-panel">

          {/* Stage indicator */}
          {activePlan && (
            <div className="plan-stage-indicator">
              {STAGE_KEYS.map((stage, i, arr) => {
                const thisIdx = STAGE_ORDER.indexOf(stage);
                const done = curStatusIdx > thisIdx;
                const active = activePlan.status === stage || (stage === 'planned' && activePlan.status === 'reviewing');
                return (
                  <React.Fragment key={stage}>
                    <div className={`plan-stage-step${done ? ' done' : ''}${active ? ' active' : ''}`}>
                      <span className="plan-stage-num">{done ? '✓' : i + 1}</span>
                      <span>{STAGE_LABELS[i]}</span>
                    </div>
                    {i < arr.length - 1 && <div className="plan-stage-connector" />}
                  </React.Fragment>
                );
              })}
            </div>
          )}

          {/* ── DEFINE: new plan ── */}
          {!activePlan && (
            <div className="card p-6 space-y-4 animate-fade-in">
              <div>
                <h3 className="text-sm font-bold text-primary uppercase tracking-wide">New Plan</h3>
                <p className="text-xs text-muted mt-1">Describe your task. AI will ask targeted questions then generate a detailed phased plan.</p>
              </div>
              <div className="form-group">
                <label className="form-label uppercase">Task Description</label>
                <textarea
                  value={planNewPrompt}
                  onChange={e => setPlanNewPrompt(e.target.value)}
                  placeholder="e.g., Add a Stripe payment integration to the NNL checkout flow, including webhook handling and order confirmation..."
                  className="form-textarea w-full h-36 text-xs"
                />
              </div>
              <div className="form-group">
                <label className="form-label uppercase">Target Project</label>
                <select value={selectedProjectId} onChange={e => setSelectedProjectId(e.target.value)} className="form-select text-xs">
                  {projects.map(p => <option key={p.id} value={p.id}>{p.name} ({p.category})</option>)}
                  {projects.length === 0 && <option value="">No projects — create one in Swarm Planner</option>}
                </select>
              </div>
              <button onClick={onAnalyze} disabled={isAnalyzing || !planNewPrompt.trim()} className="btn btn-primary btn-full py-3">
                <Sparkles className={`w-4 h-4 ${isAnalyzing ? 'animate-spin' : ''}`} />
                {isAnalyzing ? 'Analyzing Task...' : 'Analyze & Generate Questions →'}
              </button>
            </div>
          )}

          {/* ── DEFINE: loaded draft (re-analyze) ── */}
          {activePlan && activePlan.status === 'drafting' && (
            <div className="card p-6 space-y-4 animate-fade-in">
              <h3 className="text-sm font-bold text-primary uppercase">Re-Analyze Draft</h3>
              <textarea
                value={activePlan.raw_prompt}
                onChange={e => setActivePlan({ ...activePlan, raw_prompt: e.target.value })}
                className="form-textarea w-full h-36 text-xs"
              />
              <button onClick={onAnalyze} disabled={isAnalyzing} className="btn btn-primary btn-full py-3">
                <Sparkles className={`w-4 h-4 ${isAnalyzing ? 'animate-spin' : ''}`} />
                {isAnalyzing ? 'Analyzing...' : 'Analyze & Generate Questions →'}
              </button>
            </div>
          )}

          {/* ── CLARIFY stage ── */}
          {activePlan && activePlan.status === 'questioning' && (
            <div className="space-y-4 animate-fade-in">
              <div className="card p-4 space-y-2">
                <div className="flex flex-wrap gap-2">
                  {activePlan.task_type && <span className="badge badge-hw">{activePlan.task_type}</span>}
                  {activePlan.metadata?.complexity && <span className="badge badge-muted">complexity: {activePlan.metadata.complexity}</span>}
                  {(activePlan.metadata?.suggested_tools || []).map(t => <span key={t} className="plan-tool-tag">{t}</span>)}
                </div>
                <p className="text-xs text-muted leading-relaxed">{activePlan.raw_prompt.slice(0, 200)}{activePlan.raw_prompt.length > 200 ? '...' : ''}</p>
              </div>

              {activePlan.clarifications.map((q, i) => (
                <div key={q.id} className="plan-question-block">
                  <div className="plan-question-label">Q{i + 1}: {q.question}</div>
                  {q.hint && <div className="plan-question-hint">{q.hint}</div>}
                  <textarea
                    value={q.answer}
                    onChange={e => setActivePlan({
                      ...activePlan,
                      clarifications: activePlan.clarifications.map(c => c.id === q.id ? { ...c, answer: e.target.value } : c),
                    })}
                    placeholder="Your answer (press Tab to skip)..."
                    className="form-textarea w-full h-14 text-xs mt-2"
                  />
                </div>
              ))}

              <div className="flex gap-3">
                <button onClick={() => setActivePlan({ ...activePlan, status: 'drafting' })} className="btn btn-secondary">← Back</button>
                <button onClick={onGenerate} disabled={isGenerating} className="btn btn-primary flex-1 py-3">
                  <Sparkles className={`w-4 h-4 ${isGenerating ? 'animate-spin' : ''}`} />
                  {isGenerating ? 'Generating Plan...' : 'Generate Implementation Plan →'}
                </button>
              </div>
            </div>
          )}

          {/* ── REVIEW stage ── */}
          {activePlan && (activePlan.status === 'planned' || activePlan.status === 'reviewing') && (
            <div className="space-y-4 animate-fade-in">
              <div className="card p-4">
                <div className="flex items-center justify-between mb-1">
                  <span className="form-label uppercase mb-0">Plan Overview</span>
                  <span className={`plan-status-badge plan-status-${activePlan.status}`}>{activePlan.status}</span>
                </div>
                <p className="text-xs text-primary font-semibold leading-relaxed">{activePlan.title || activePlan.raw_prompt.slice(0, 120)}</p>
                <p className="text-[10px] text-muted mt-1">{activePlan.phases.length} phases · {activePlan.phases.filter(p => p.checked).length} selected for queue</p>
              </div>

              <div className="space-y-3">
                {activePlan.phases.map((phase, idx) => (
                  <div key={phase.id} className={`plan-phase-card${phase.checked ? '' : ' inactive'}`}>
                    <div className="plan-phase-header">
                      <input
                        type="checkbox"
                        checked={phase.checked}
                        onChange={e => onUpdatePhase(phase.id, { checked: e.target.checked })}
                        className="rounded border-[var(--c-card-border)] mt-0.5 flex-shrink-0"
                      />
                      <input
                        type="text"
                        value={phase.title}
                        onChange={e => onUpdatePhase(phase.id, { title: e.target.value })}
                        className="plan-phase-title-input flex-1"
                      />
                      <div className="plan-phase-actions">
                        <button onClick={() => onEnhancePhase(phase.id)} disabled={!!enhancingPhaseId}
                          className="btn btn-secondary btn-sm flex items-center gap-1" title="AI enhance this phase">
                          <Wand2 className={`w-3 h-3 ${enhancingPhaseId === phase.id ? 'animate-spin' : ''}`} />
                          {enhancingPhaseId === phase.id ? '…' : 'Enhance'}
                        </button>
                        <button onClick={() => onMovePhase(idx, -1)} disabled={idx === 0} className="btn btn-secondary btn-sm btn-icon" title="Move up">↑</button>
                        <button onClick={() => onMovePhase(idx, 1)} disabled={idx === activePlan.phases.length - 1} className="btn btn-secondary btn-sm btn-icon" title="Move down">↓</button>
                        <button onClick={() => onDeletePhase(phase.id)} className="btn btn-danger btn-sm btn-icon" title="Remove">
                          <Trash2 className="w-3 h-3" />
                        </button>
                      </div>
                    </div>

                    {phase.checked && (
                      <div className="mt-3 space-y-2">
                        <textarea
                          value={phase.description}
                          onChange={e => onUpdatePhase(phase.id, { description: e.target.value })}
                          placeholder="Phase description..."
                          className="form-textarea w-full h-10 text-[11px]"
                        />
                        <div>
                          <span className="form-label uppercase text-[9px] block mb-1">Steps (one per line)</span>
                          <textarea
                            value={phase.steps.join('\n')}
                            onChange={e => onUpdatePhase(phase.id, { steps: e.target.value.split('\n') })}
                            placeholder={"Step 1\nStep 2\nStep 3"}
                            className="form-textarea w-full plan-steps-area"
                          />
                        </div>
                        <div>
                          <span className="form-label uppercase text-[9px] block mb-1">Notes & Reminders</span>
                          <textarea
                            value={phase.notes}
                            onChange={e => onUpdatePhase(phase.id, { notes: e.target.value })}
                            placeholder="Edge cases, pitfalls, dependencies..."
                            className="form-textarea w-full h-10 text-[11px]"
                          />
                        </div>
                        <div className="plan-phase-meta">
                          <div className="form-group mb-0">
                            <span className="form-label uppercase text-[9px] block mb-1">Hardware</span>
                            <select value={phase.hardware_req} onChange={e => onUpdatePhase(phase.id, { hardware_req: e.target.value })} className="form-select text-[11px]">
                              <option value="llm_31b">gemma4:31b — Reasoning</option>
                              <option value="llm_code_32b">nnl-coder — Code</option>
                              <option value="llm_26b">gemma4:26b — Content</option>
                              <option value="llm_8b">gemma4:8b — Audit</option>
                            </select>
                          </div>
                          <div className="form-group mb-0">
                            <span className="form-label uppercase text-[9px] block mb-1">Tools (comma-separated)</span>
                            <input
                              type="text"
                              value={phase.tools.join(', ')}
                              onChange={e => onUpdatePhase(phase.id, { tools: e.target.value.split(',').map(t => t.trim()).filter(Boolean) })}
                              placeholder="read_file, write_file, terminal"
                              className="form-input text-xs"
                            />
                          </div>
                        </div>
                      </div>
                    )}
                  </div>
                ))}
              </div>

              <div className="card p-4 flex items-center justify-between gap-4 flex-wrap">
                <button onClick={onAddPhase} className="btn btn-secondary btn-sm flex items-center gap-1.5">
                  <Plus className="w-3.5 h-3.5" /> Add Phase
                </button>
                <div className="flex items-center gap-3 flex-wrap">
                  {planQueueStatus && <span className="text-xs text-muted animate-pulse">{planQueueStatus}</span>}
                  <select value={selectedProjectId} onChange={e => setSelectedProjectId(e.target.value)} className="form-select text-xs">
                    {projects.map(p => <option key={p.id} value={p.id}>{p.name}</option>)}
                  </select>
                  <button
                    onClick={onQueuePlan}
                    disabled={isQueuingPlan || activePlan.phases.filter(p => p.checked).length === 0 || !selectedProjectId}
                    className="btn btn-primary py-2 flex items-center gap-1.5"
                  >
                    <RefreshCw className={`w-3.5 h-3.5 ${isQueuingPlan ? 'animate-spin' : ''}`} />
                    Queue {activePlan.phases.filter(p => p.checked).length} Phases
                  </button>
                </div>
              </div>
            </div>
          )}

          {/* ── QUEUED stage ── */}
          {activePlan && activePlan.status === 'queued' && (
            <div className="card p-10 text-center space-y-4 animate-fade-in">
              <div className="text-4xl text-[var(--c-success)]">✓</div>
              <div>
                <h3 className="text-sm font-bold text-primary">Plan Queued!</h3>
                <p className="text-xs text-muted mt-1">{activePlan.queued_task_ids.length} tasks enqueued to the Grid as a sequential pipeline.</p>
              </div>
              <div className="flex flex-wrap gap-1 justify-center">
                {activePlan.queued_task_ids.map(id => (
                  <span key={id} className="badge badge-pending font-mono text-[10px]">{id.slice(0, 8)}</span>
                ))}
              </div>
              <div className="flex gap-3 justify-center">
                <button onClick={onNavigateToTasks} className="btn btn-primary">View Task Queue →</button>
                <button onClick={() => { setActivePlan(null); setPlanNewPrompt(''); }} className="btn btn-secondary">New Plan</button>
              </div>
            </div>
          )}

          {/* ── Empty wizard (no plan selected, no new prompt) ── */}
          {!activePlan && !planNewPrompt && plans.length > 0 && (
            <div className="flex flex-col items-center justify-center py-24 text-center text-muted space-y-3">
              <Map className="w-8 h-8 opacity-20" />
              <p className="text-xs">Select a plan from the list or create a new one.</p>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}
