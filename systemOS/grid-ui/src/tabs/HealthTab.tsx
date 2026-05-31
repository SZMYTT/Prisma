import React, { useState } from 'react';
import { Activity, Apple, Heart, ListTodo, Sparkles, Moon, BarChart3, Plus } from 'lucide-react';

interface Biomarker {
  name: string;
  value: number;
  unit: string;
  min: number;
  max: number;
  date: string;
}

export default function HealthTab() {
  const [activeSubTab, setActiveSubTab] = useState<'overview' | 'biomarkers' | 'nutrition' | 'training'>('overview');

  // Seed sample data
  const biomarkers: Biomarker[] = [
    { name: 'Vitamin D', value: 82.4, unit: 'nmol/L', min: 75.0, max: 200.0, date: '2026-05-15' },
    { name: 'Total Cholesterol', value: 185.0, unit: 'mg/dL', min: 100.0, max: 200.0, date: '2026-05-15' },
    { name: 'Testosterone', value: 680.0, unit: 'ng/dL', min: 300.0, max: 1000.0, date: '2026-05-15' },
    { name: 'HbA1c', value: 5.2, unit: '%', min: 4.0, max: 5.6, date: '2026-05-15' }
  ];

  return (
    <div className="space-y-6 text-left">
      <div className="page-header">
        <div>
          <h2 className="page-title text-primary">Health Personal Data Platform</h2>
          <p className="page-subtitle text-muted">Biomarker analytics, progressive macro tracking, and sleep metrics engine.</p>
        </div>

        {/* Sub Navigation */}
        <div className="flex gap-1.5 bg-[var(--c-input-bg)] p-1 rounded-lg border border-[var(--c-card-border)]">
          {(['overview', 'biomarkers', 'nutrition', 'training'] as const).map(tab => (
            <button
              key={tab}
              onClick={() => setActiveSubTab(tab)}
              className={`px-3 py-1.5 rounded-md text-xs font-bold font-mono uppercase tracking-wider transition-all duration-200 ${
                activeSubTab === tab
                  ? 'bg-[var(--c-active-dark)] text-[var(--c-text-on-dark)] shadow-sm'
                  : 'text-muted hover:text-[var(--c-text-primary)]'
              }`}
            >
              {tab}
            </button>
          ))}
        </div>
      </div>

      {/* ── OVERVIEW TAB ─────────────────────────────────────────────────── */}
      {activeSubTab === 'overview' && (
        <div className="space-y-6 animate-fade-in">
          {/* Top Quick Stats */}
          <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
            {/* Sleep card */}
            <div className="card flex items-center gap-4">
              <div className="p-3 rounded-xl bg-[var(--c-input-bg)] border border-[var(--c-card-border)] text-[var(--c-gold)]">
                <Moon className="w-6 h-6 animate-pulse" />
              </div>
              <div>
                <span className="stat-label text-muted">Sleep Quality</span>
                <h4 className="text-xl font-bold font-mono text-primary mt-0.5">88% <span className="text-xs text-success">Optimal</span></h4>
                <p className="text-[10px] text-muted mt-1 font-mono">Duration: 7h 45m | Deep: 2h 12m</p>
              </div>
            </div>

            {/* Biomarkers status */}
            <div className="card flex items-center gap-4">
              <div className="p-3 rounded-xl bg-[var(--c-input-bg)] border border-[var(--c-card-border)] text-success">
                <Heart className="w-6 h-6" />
              </div>
              <div>
                <span className="stat-label text-muted">Active Biomarkers</span>
                <h4 className="text-xl font-bold font-mono text-primary mt-0.5">4/4 <span className="text-xs text-success">In Range</span></h4>
                <p className="text-[10px] text-muted mt-1 font-mono">Last Panel: 10 days ago (Clean)</p>
              </div>
            </div>

            {/* Daily Macros summary */}
            <div className="card flex items-center gap-4">
              <div className="p-3 rounded-xl bg-[var(--c-input-bg)] border border-[var(--c-card-border)] text-[var(--c-gold)]">
                <Apple className="w-6 h-6" />
              </div>
              <div>
                <span className="stat-label text-muted">KCal Intake</span>
                <h4 className="text-xl font-bold font-mono text-primary mt-0.5">1,850 <span className="text-xs text-muted">/ 2,400 kcal</span></h4>
                <p className="text-[10px] text-muted mt-1 font-mono">Protein: 140g / 180g (Remaining: 40g)</p>
              </div>
            </div>
          </div>

          {/* Bottom overview grid */}
          <div className="grid grid-cols-1 lg:grid-cols-2 gap-6">
            {/* Macro progressive trackers */}
            <div className="card space-y-4">
              <h3 className="card-title">Daily Macronutrient Ledger</h3>
              <div className="space-y-3 font-mono text-xs">
                {/* Protein */}
                <div className="space-y-1">
                  <div className="flex justify-between">
                    <span className="font-bold">Protein</span>
                    <span className="text-muted">140g / 180g</span>
                  </div>
                  <div className="h-2.5 w-full bg-[var(--c-input-bg)] rounded-full overflow-hidden border border-[var(--c-card-border)]">
                    <div className="h-full bg-success rounded-full" style={{ width: '77%' }} />
                  </div>
                </div>
                {/* Carbs */}
                <div className="space-y-1">
                  <div className="flex justify-between">
                    <span className="font-bold">Carbohydrates</span>
                    <span className="text-muted">180g / 250g</span>
                  </div>
                  <div className="h-2.5 w-full bg-[var(--c-input-bg)] rounded-full overflow-hidden border border-[var(--c-card-border)]">
                    <div className="h-full bg-[var(--c-gold)] rounded-full" style={{ width: '72%' }} />
                  </div>
                </div>
                {/* Fats */}
                <div className="space-y-1">
                  <div className="flex justify-between">
                    <span className="font-bold">Fats</span>
                    <span className="text-muted">65g / 80g</span>
                  </div>
                  <div className="h-2.5 w-full bg-[var(--c-input-bg)] rounded-full overflow-hidden border border-[var(--c-card-border)]">
                    <div className="h-full bg-[var(--c-gold-dark)] rounded-full" style={{ width: '81%' }} />
                  </div>
                </div>
              </div>
            </div>

            {/* Quick lift records */}
            <div className="card space-y-3">
              <h3 className="card-title">Progression Milestones</h3>
              <div className="space-y-2 text-xs font-mono">
                <div className="flex justify-between p-2 rounded bg-[var(--c-input-bg)] border border-[var(--c-card-border)]">
                  <span className="font-bold">Deadlift (1RM Est.)</span>
                  <span className="text-success">180 kg (+5 kg)</span>
                </div>
                <div className="flex justify-between p-2 rounded bg-[var(--c-input-bg)] border border-[var(--c-card-border)]">
                  <span className="font-bold">Bench Press</span>
                  <span className="text-primary">110 kg (Stable)</span>
                </div>
                <div className="flex justify-between p-2 rounded bg-[var(--c-input-bg)] border border-[var(--c-card-border)]">
                  <span className="font-bold">Barbell Squat</span>
                  <span className="text-success">145 kg (+2 kg)</span>
                </div>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ── BIOMARKERS TAB ───────────────────────────────────────────────── */}
      {activeSubTab === 'biomarkers' && (
        <div className="card font-mono text-xs text-left animate-fade-in">
          <div className="table-header">
            <span className="table-title">Biomarker Ranges & Reference Limits</span>
            <span className="badge badge-completed">Clean Panel</span>
          </div>
          <table className="data-table">
            <thead>
              <tr>
                <th>Marker</th>
                <th>Measured Value</th>
                <th>Status</th>
                <th>Reference Range</th>
                <th>Last Update</th>
              </tr>
            </thead>
            <tbody>
              {biomarkers.map(b => {
                const pct = Math.min(100, Math.max(0, ((b.value - b.min) / (b.max - b.min)) * 100));
                return (
                  <tr key={b.name} className="data-table-row">
                    <td className="cell-name font-bold">{b.name}</td>
                    <td className="cell-num">{b.value} <span className="text-xs text-muted">{b.unit}</span></td>
                    <td>
                      <span className="badge badge-completed">In Range</span>
                    </td>
                    <td>
                      <div className="space-y-1">
                        <span className="text-[10px] text-muted">{b.min} - {b.max} {b.unit}</span>
                        <div className="h-1.5 w-32 bg-[var(--c-input-bg)] rounded-full overflow-hidden border border-[var(--c-card-border)]">
                          <div className="h-full bg-success" style={{ width: `${pct}%` }} />
                        </div>
                      </div>
                    </td>
                    <td className="cell-muted">{b.date}</td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </div>
      )}

      {/* ── NUTRITION TAB ────────────────────────────────────────────────── */}
      {activeSubTab === 'nutrition' && (
        <div className="card space-y-4 animate-fade-in">
          <div className="flex items-center justify-between border-b border-[var(--c-card-border)] pb-3">
            <h3 className="card-title">Nutrition Log</h3>
            <button className="btn btn-secondary btn-sm flex items-center gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Log Food Entry
            </button>
          </div>
          <div className="space-y-3 font-mono text-xs">
            <div className="p-3 bg-[var(--c-input-bg)] border border-[var(--c-card-border)] rounded-lg flex items-center justify-between">
              <div>
                <span className="font-bold block text-primary text-sm">Alice's Protein Pancakes</span>
                <span className="text-muted block mt-0.5">Breakfast (350g) | 480 kcal</span>
              </div>
              <div className="text-right">
                <span className="badge badge-completed block">Pro: 42g</span>
                <span className="text-[10px] text-muted block mt-1">Carbs: 55g | Fat: 8g</span>
              </div>
            </div>
            <div className="p-3 bg-[var(--c-input-bg)] border border-[var(--c-card-border)] rounded-lg flex items-center justify-between">
              <div>
                <span className="font-bold block text-primary text-sm">Beef & Jasmine Rice Bowl</span>
                <span className="text-muted block mt-0.5">Lunch (500g) | 720 kcal</span>
              </div>
              <div className="text-right">
                <span className="badge badge-completed block">Pro: 55g</span>
                <span className="text-[10px] text-muted block mt-1">Carbs: 85g | Fat: 14g</span>
              </div>
            </div>
          </div>
        </div>
      )}

      {/* ── TRAINING TAB ─────────────────────────────────────────────────── */}
      {activeSubTab === 'training' && (
        <div className="card space-y-4 animate-fade-in">
          <div className="flex items-center justify-between border-b border-[var(--c-card-border)] pb-3">
            <h3 className="card-title">Strength Progression Log</h3>
            <button className="btn btn-secondary btn-sm flex items-center gap-1.5">
              <Plus className="w-3.5 h-3.5" /> Log Set
            </button>
          </div>
          <div className="space-y-3 font-mono text-xs">
            <div className="p-3 bg-[var(--c-input-bg)] border border-[var(--c-card-border)] rounded-lg">
              <div className="flex justify-between border-b border-[var(--c-card-border)] pb-1.5 mb-1.5">
                <span className="font-bold text-primary text-sm">Barbell Bench Press</span>
                <span className="text-muted">Target: 4 sets × 6 reps</span>
              </div>
              <div className="grid grid-cols-4 gap-2 text-center text-[11px]">
                <div className="p-1 rounded bg-[var(--c-card)] border border-[var(--c-card-border)]">Set 1: 95kg × 6 (RPE 8)</div>
                <div className="p-1 rounded bg-[var(--c-card)] border border-[var(--c-card-border)]">Set 2: 95kg × 6 (RPE 8)</div>
                <div className="p-1 rounded bg-[var(--c-card)] border border-[var(--c-card-border)]">Set 3: 95kg × 6 (RPE 8.5)</div>
                <div className="p-1 rounded bg-[var(--c-card)] border border-[var(--c-card-border)]">Set 4: 95kg × 6 (RPE 9)</div>
              </div>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
