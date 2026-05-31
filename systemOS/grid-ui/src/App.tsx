import React, { useState, useEffect, useRef, useCallback } from 'react';
import {
  Activity, Database, Terminal, Sliders, X, AlertTriangle,
  Server, Layers, ArrowUp, RefreshCw, TerminalSquare,
  Sun, Moon,
  Package, MessageSquare, Search, BookMarked,
  Wand2, Plus, Trash2, Map, Camera
} from 'lucide-react';

import type {
  GridTask, GridNode, QueueDepth, CategorySetting, LogEntry, Project,
  HermesSkill, HermesSession, HermesPlugin,
  Plan, PlanPhase,
} from './types';
import { getStatusBadge, getCapBadge, getStepIcon } from './helpers';

import OverviewTab      from './tabs/OverviewTab';
import TasksTab         from './tabs/TasksTab';
import ConsolesTab      from './tabs/ConsolesTab';
import CategoriesTab    from './tabs/CategoriesTab';
import SoulTab          from './tabs/SoulTab';
import SkillsTab        from './tabs/SkillsTab';
import SessionsTab      from './tabs/SessionsTab';
import HermesPluginsTab from './tabs/HermesPluginsTab';
import PlanDevTab       from './tabs/PlanDevTab';
import OverridesTab     from './tabs/OverridesTab';
import HealthTab        from './tabs/HealthTab';
import InstagramTab     from './tabs/InstagramTab';
import GeminiCommandBar from './components/GeminiCommandBar';

// ── Types used locally ─────────────────────────────────────────────────────────

type ActiveTab = 'overview' | 'tasks' | 'consoles' | 'categories' | 'plandev'
               | 'soul' | 'overrides' | 'skills' | 'sessions' | 'hermesplugins'
               | 'health' | 'instagram';

// ── App Shell ──────────────────────────────────────────────────────────────────

export default function App() {
  const [theme, setTheme] = useState<'light' | 'dark'>(() =>
    (localStorage.getItem('theme') as 'light' | 'dark') || 'dark'
  );
  useEffect(() => {
    document.documentElement.setAttribute('data-theme', theme);
    localStorage.setItem('theme', theme);
  }, [theme]);

  const [activeTab, setActiveTab] = useState<ActiveTab>('overview');

  // ── Shared state ──────────────────────────────────────────────────────────
  const [tasks, setTasks]             = useState<GridTask[]>([]);
  const [nodes, setNodes]             = useState<GridNode[]>([]);
  const [queueDepths, setQueueDepths] = useState<QueueDepth[]>([]);
  const [categories, setCategories]   = useState<CategorySetting[]>([]);
  const [nodeLogs, setNodeLogs]       = useState<Record<string, LogEntry[]>>({});
  const [projects, setProjects]       = useState<Project[]>([]);
  const [selectedProjectId, setSelectedProjectId] = useState<string>('');
  const [selectedTask, setSelectedTask] = useState<GridTask | null>(null);
  const [loading, setLoading]         = useState(true);
  const [error, setError]             = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);
  const hasSeeded = useRef(false);

  // ── Soul tab state ────────────────────────────────────────────────────────
  const [soulContent, setSoulContent] = useState('');
  const [soulPath, setSoulPath]       = useState('');
  const [isSavingSoul, setIsSavingSoul] = useState(false);
  const [soulStatus, setSoulStatus]   = useState<string | null>(null);

  // ── Hermes tabs state ─────────────────────────────────────────────────────
  const [hermesSkills, setHermesSkills]     = useState<HermesSkill[]>([]);
  const [hermesSessions, setHermesSessions] = useState<HermesSession[]>([]);
  const [hermesPlugins, setHermesPlugins]   = useState<HermesPlugin[]>([]);
  const [selectedSkill, setSelectedSkill]   = useState<HermesSkill | null>(null);
  const [skillSearch, setSkillSearch]       = useState('');
  const [skillBody, setSkillBody]           = useState('');

  // ── Plan Dev state ────────────────────────────────────────────────────────
  const [plans, setPlans]               = useState<Plan[]>([]);
  const [activePlan, setActivePlan]     = useState<Plan | null>(null);
  const [planNewPrompt, setPlanNewPrompt] = useState('');
  const [isAnalyzing, setIsAnalyzing]   = useState(false);
  const [isGenerating, setIsGenerating] = useState(false);
  const [enhancingPhaseId, setEnhancingPhaseId] = useState<string | null>(null);
  const [isQueuingPlan, setIsQueuingPlan] = useState(false);
  const [planQueueStatus, setPlanQueueStatus] = useState<string | null>(null);

  const hubUrl = '';

  // ── Log helper ────────────────────────────────────────────────────────────
  const addNodeLog = useCallback((nodeId: string, text: string, level: LogEntry['level'] = 'INFO') => {
    const ts = new Date().toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
    setNodeLogs(prev => ({
      ...prev,
      [nodeId]: [...(prev[nodeId] || []).slice(-99), { text, level, timestamp: ts }],
    }));
  }, []);

  // ── Data fetching ─────────────────────────────────────────────────────────
  const fetchData = useCallback(async (silent = false) => {
    if (!silent) setLoading(true);
    setIsRefreshing(true);
    try {
      const [taskRes, nodesRes, depthRes, catsRes, projRes, skillsRes, sessionsRes, pluginsRes] = await Promise.all([
        fetch(`${hubUrl}/api/tasks/list?limit=200`),
        fetch(`${hubUrl}/api/nodes/`),
        fetch(`${hubUrl}/api/queue/depth`),
        fetch(`${hubUrl}/api/categories`),
        fetch(`${hubUrl}/api/projects`),
        fetch(`${hubUrl}/api/hermes/skills`),
        fetch(`${hubUrl}/api/hermes/sessions`),
        fetch(`${hubUrl}/api/hermes/plugins`),
      ]);
      const taskData: GridTask[] = taskRes.ok ? await taskRes.json() : [];
      setTasks(taskData);
      setNodes(nodesRes.ok ? await nodesRes.json() : []);
      setQueueDepths(depthRes.ok ? await depthRes.json() : []);
      setCategories(catsRes.ok ? await catsRes.json() : []);
      const projData = projRes.ok ? await projRes.json() : [];
      setProjects(projData);
      if (projData.length > 0 && !selectedProjectId) setSelectedProjectId(projData[0].id);
      
      if (skillsRes.ok) setHermesSkills((await skillsRes.json()).skills || []);
      if (sessionsRes.ok) setHermesSessions((await sessionsRes.json()).sessions || []);
      if (pluginsRes.ok) setHermesPlugins((await pluginsRes.json()).plugins || []);

      setError(null);
      if (!hasSeeded.current) {
        hasSeeded.current = true;
        taskData.forEach(task => {
          if (task.node_id && (task.status === 'RUNNING' || task.status === 'LOCKED')) {
            addNodeLog(task.node_id, `Task ${task.id.slice(0, 8)} is ${task.status}${task.target_model ? ` [${task.target_model}]` : ''}`, 'INFO');
          }
        });
      }
    } catch {
      setError('Failed to connect to GTQ Hub — is grid-hub running?');
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  }, [addNodeLog, selectedProjectId]);

  // ── SSE stream ────────────────────────────────────────────────────────────
  useEffect(() => {
    fetchData();
    const es = new EventSource(`${hubUrl}/api/stream/events`);
    es.addEventListener('task_updated', (event: any) => {
      const data = JSON.parse(event.data);
      fetch(`${hubUrl}/api/tasks/${data.id}`)
        .then(r => r.json())
        .then(task => {
          fetchData(true);
          if (task.node_id) {
            let text = `Task ${task.id.slice(0, 8)} → ${task.status}`;
            if (task.status === 'COMPLETED' && task.total_tokens) {
              text += ` · ${task.total_tokens.toLocaleString()} tok`;
              if (task.tokens_per_sec) text += ` @ ${task.tokens_per_sec.toFixed(1)} t/s`;
              if (task.duration_ms) text += ` in ${(task.duration_ms / 1000).toFixed(1)}s`;
            } else if (task.target_model && task.status !== 'COMPLETED') {
              text += ` [${task.target_model}]`;
            }
            const level: LogEntry['level'] =
              task.status === 'FAILED' ? 'ERROR' : task.status === 'COMPLETED' ? 'SUCCESS' : 'INFO';
            addNodeLog(task.node_id, text, level);
          }
          if (selectedTask && selectedTask.id === data.id) setSelectedTask(task);
        })
        .catch(() => fetchData(true));
    });
    es.addEventListener('node_log', (event: any) => {
      const d = JSON.parse(event.data);
      const level: LogEntry['level'] =
        d.level === 'ERROR' ? 'ERROR' : d.level === 'WARNING' ? 'WARNING' : d.level === 'SUCCESS' ? 'SUCCESS' : 'INFO';
      addNodeLog(d.node_id, d.text, level);
    });
    es.addEventListener('categories_updated', () => fetchData(true));
    es.addEventListener('override_triggered', (event: any) => {
      fetchData(true);
      const d = JSON.parse(event.data);
      setNodeLogs(prev => {
        const updated = { ...prev };
        Object.keys(updated).forEach(id => {
          const ts = new Date().toLocaleTimeString('en-GB', { hour: '2-digit', minute: '2-digit', second: '2-digit' });
          updated[id] = [...(updated[id] || []).slice(-99), { text: `⚡ OVERRIDE: ${d.payload}`, level: 'WARNING', timestamp: ts }];
        });
        return updated;
      });
    });
    es.onerror = () => es.close();
    return () => es.close();
  }, [selectedTask, fetchData, addNodeLog]);

  // ── Hermes fetchers ───────────────────────────────────────────────────────
  const fetchHermesSkills = useCallback(async () => {
    try {
      const res = await fetch(`${hubUrl}/api/hermes/skills`);
      if (res.ok) setHermesSkills((await res.json()).skills || []);
    } catch { /* silent */ }
  }, []);

  const fetchHermesSessions = useCallback(async () => {
    try {
      const res = await fetch(`${hubUrl}/api/hermes/sessions`);
      if (res.ok) setHermesSessions((await res.json()).sessions || []);
    } catch { /* silent */ }
  }, []);

  const fetchHermesPlugins = useCallback(async () => {
    try {
      const res = await fetch(`${hubUrl}/api/hermes/plugins`);
      if (res.ok) setHermesPlugins((await res.json()).plugins || []);
    } catch { /* silent */ }
  }, []);

  const fetchSoul = useCallback(async () => {
    try {
      const res = await fetch(`${hubUrl}/api/hermes/soul`);
      if (res.ok) {
        const data = await res.json();
        setSoulContent(data.content || '');
        setSoulPath(data.path || '');
      } else {
        setSoulStatus('Failed to load SOUL.md');
      }
    } catch { setSoulStatus('Failed to connect for SOUL.md'); }
  }, []);

  const fetchPlans = useCallback(async () => {
    try {
      const res = await fetch(`${hubUrl}/api/plans`);
      if (res.ok) setPlans(await res.json());
    } catch { /* silent */ }
  }, []);

  useEffect(() => {
    if (activeTab === 'soul') fetchSoul();
    if (activeTab === 'skills') fetchHermesSkills();
    if (activeTab === 'sessions') fetchHermesSessions();
    if (activeTab === 'hermesplugins') fetchHermesPlugins();
    if (activeTab === 'plandev') {
      fetchPlans();
      if (!selectedProjectId && projects.length > 0) setSelectedProjectId(projects[0].id);
    }
  }, [activeTab, fetchSoul, fetchHermesSkills, fetchHermesSessions, fetchHermesPlugins, fetchPlans, projects, selectedProjectId]);

  // ── Actions ───────────────────────────────────────────────────────────────
  const handleBumpPriority = async (taskId: string) => {
    await fetch(`${hubUrl}/api/tasks/${taskId}/bump`, { method: 'POST' }).catch(() => null);
    fetchData(true);
  };
  const handleKillTask = async (taskId: string) => {
    if (!confirm('Are you sure you want to kill this task?')) return;
    await fetch(`${hubUrl}/api/tasks/${taskId}/kill`, { method: 'POST' }).catch(() => null);
    fetchData(true);
  };
  const handleRequeueTask = async (taskId: string) => {
    await fetch(`${hubUrl}/api/tasks/${taskId}/requeue`, { method: 'POST' }).catch(() => null);
    fetchData(true);
  };
  const handleSaveCategory = async (category: string, systemPrompt: string, affinityHardware: string, maxRetries: number) => {
    const res = await fetch(`${hubUrl}/api/categories`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ category, system_prompt: systemPrompt, affinity_hardware: affinityHardware, max_retries: maxRetries }),
    }).catch(() => null);
    if (res?.ok) fetchData(true);
    else alert('Failed to save category.');
  };

  const handleSaveSoul = async () => {
    setIsSavingSoul(true);
    setSoulStatus('Saving...');
    try {
      const res = await fetch(`${hubUrl}/api/hermes/soul`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ content: soulContent }),
      });
      if (res.ok) { setSoulStatus('SOUL.md saved successfully.'); setTimeout(() => setSoulStatus(null), 3000); }
      else setSoulStatus('Failed to save SOUL.md');
    } catch { setSoulStatus('Failed to connect to save SOUL.md'); }
    finally { setIsSavingSoul(false); }
  };

  const handleSkillSelect = async (skill: HermesSkill) => {
    setSelectedSkill(skill);
    setSkillBody('');
    try {
      const res = await fetch(`${hubUrl}/api/hermes/skills/${encodeURIComponent(skill.name)}`);
      if (res.ok) setSkillBody((await res.json()).body || '');
    } catch { /* silent */ }
  };

  // ── Plan Dev handlers ─────────────────────────────────────────────────────
  const handleAnalyzePlan = async () => {
    const promptToUse = activePlan ? activePlan.raw_prompt : planNewPrompt;
    if (!promptToUse.trim()) return;
    setIsAnalyzing(true);
    setPlanQueueStatus(null);
    try {
      let planId = activePlan?.id;
      if (!planId) {
        const res = await fetch(`${hubUrl}/api/plans`, {
          method: 'POST', headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ raw_prompt: promptToUse, project_id: selectedProjectId || null }),
        });
        if (!res.ok) throw new Error('Failed to create plan');
        planId = (await res.json()).id;
      } else {
        await fetch(`${hubUrl}/api/plans/${planId}`, {
          method: 'PUT', headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ raw_prompt: activePlan!.raw_prompt }),
        });
      }
      const analyzeRes = await fetch(`${hubUrl}/api/plans/${planId}/analyze`, { method: 'POST' });
      if (!analyzeRes.ok) throw new Error('Analysis failed');
      const updated: Plan = await (await fetch(`${hubUrl}/api/plans/${planId}`)).json();
      setActivePlan(updated);
      setPlans(prev => prev.some(p => p.id === planId) ? prev.map(p => p.id === planId ? updated : p) : [updated, ...prev]);
      setPlanNewPrompt('');
    } catch (e: any) { alert(e.message || 'Analysis failed'); }
    finally { setIsAnalyzing(false); }
  };

  const handleGeneratePlan = async () => {
    if (!activePlan) return;
    setIsGenerating(true);
    try {
      await fetch(`${hubUrl}/api/plans/${activePlan.id}`, {
        method: 'PUT', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ clarifications: activePlan.clarifications }),
      });
      const genRes = await fetch(`${hubUrl}/api/plans/${activePlan.id}/generate`, { method: 'POST' });
      if (!genRes.ok) throw new Error('Generation failed');
      const updated: Plan = await (await fetch(`${hubUrl}/api/plans/${activePlan.id}`)).json();
      setActivePlan(updated);
      setPlans(prev => prev.map(p => p.id === updated.id ? updated : p));
    } catch (e: any) { alert(e.message || 'Plan generation failed'); }
    finally { setIsGenerating(false); }
  };

  const handleEnhancePhase = async (phaseId: string) => {
    if (!activePlan) return;
    setEnhancingPhaseId(phaseId);
    try {
      await fetch(`${hubUrl}/api/plans/${activePlan.id}`, {
        method: 'PUT', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phases: activePlan.phases }),
      });
      const res = await fetch(`${hubUrl}/api/plans/${activePlan.id}/enhance-phase`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phase_id: phaseId }),
      });
      if (!res.ok) throw new Error('Enhancement failed');
      const data = await res.json();
      setActivePlan(prev => prev ? { ...prev, phases: data.phases } : prev);
      setPlans(prev => prev.map(p => p.id === activePlan.id ? { ...p, phases: data.phases } : p));
    } catch (e: any) { alert(e.message || 'Phase enhancement failed'); }
    finally { setEnhancingPhaseId(null); }
  };

  const handleQueuePlan = async () => {
    if (!activePlan || !selectedProjectId) { alert('Please select a project before queuing'); return; }
    const checked = activePlan.phases.filter(p => p.checked);
    if (checked.length === 0) { alert('Select at least one phase'); return; }
    setIsQueuingPlan(true);
    setPlanQueueStatus('Saving phases...');
    try {
      await fetch(`${hubUrl}/api/plans/${activePlan.id}`, {
        method: 'PUT', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phases: activePlan.phases }),
      });
      setPlanQueueStatus('Queuing...');
      const res = await fetch(`${hubUrl}/api/plans/${activePlan.id}/queue`, {
        method: 'POST', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ phase_ids: checked.map(p => p.id), project_id: selectedProjectId }),
      });
      if (!res.ok) throw new Error('Queuing failed');
      const data = await res.json();
      const updated: Plan = await (await fetch(`${hubUrl}/api/plans/${activePlan.id}`)).json();
      setActivePlan(updated);
      setPlans(prev => prev.map(p => p.id === updated.id ? updated : p));
      setPlanQueueStatus(`${data.task_ids.length} tasks queued!`);
      fetchData(true);
      setTimeout(() => { setActiveTab('tasks'); setPlanQueueStatus(null); setIsQueuingPlan(false); }, 2000);
    } catch (e: any) {
      alert(e.message || 'Queuing failed');
      setIsQueuingPlan(false); setPlanQueueStatus(null);
    }
  };

  const handleDeletePlan = async (planId: string) => {
    if (!confirm('Delete this plan?')) return;
    await fetch(`${hubUrl}/api/plans/${planId}`, { method: 'DELETE' }).catch(() => null);
    setPlans(prev => prev.filter(p => p.id !== planId));
    if (activePlan?.id === planId) { setActivePlan(null); setPlanNewPrompt(''); }
  };

  const handleSendToPlanner = (prompt: string, category: string) => {
    setActiveTab('plandev');
    setPlanNewPrompt(prompt);
    const match = projects.find(p => p.category === category);
    if (match) {
      setSelectedProjectId(match.id);
    }
  };

  const updateActivePlanPhase = (phaseId: string, updates: Partial<PlanPhase>) =>
    setActivePlan(prev => prev ? { ...prev, phases: prev.phases.map(p => p.id === phaseId ? { ...p, ...updates } : p) } : prev);

  const moveActivePlanPhase = (idx: number, dir: -1 | 1) =>
    setActivePlan(prev => {
      if (!prev) return prev;
      const phases = [...prev.phases];
      const ni = idx + dir;
      if (ni < 0 || ni >= phases.length) return prev;
      [phases[idx], phases[ni]] = [phases[ni], phases[idx]];
      return { ...prev, phases };
    });

  const deleteActivePlanPhase = (phaseId: string) =>
    setActivePlan(prev => prev ? { ...prev, phases: prev.phases.filter(p => p.id !== phaseId) } : prev);

  const addActivePlanPhase = () =>
    setActivePlan(prev => prev ? {
      ...prev,
      phases: [...prev.phases, {
        id: `phase_${Date.now()}`, title: 'New Phase', description: '',
        steps: [], tools: [], hardware_req: 'llm_31b', notes: '', checked: true,
      }],
    } : prev);

  // ── Nav helper ────────────────────────────────────────────────────────────
  const navBtn = (tab: ActiveTab, icon: React.ReactNode, label: string) => (
    <button onClick={() => setActiveTab(tab)} className={`sidebar-nav-item ${activeTab === tab ? 'active' : ''}`}>
      {icon}<span>{label}</span>
    </button>
  );

  // ── Drawer data ───────────────────────────────────────────────────────────
  const isHermesTask = selectedTask && (selectedTask.project_category === 'hermes_agent' || selectedTask.hardware_req === 'hermes_agent');
  let hermesLogs: any[] = [], hermesMemories: string[] = [];
  if (selectedTask?.results) {
    try {
      const r = typeof selectedTask.results === 'string' ? JSON.parse(selectedTask.results) : selectedTask.results;
      if (Array.isArray((r as any)?.agent_logs)) hermesLogs = (r as any).agent_logs;
      if (Array.isArray((r as any)?.memories)) hermesMemories = (r as any).memories;
    } catch {}
  }

  // ── Render ────────────────────────────────────────────────────────────────
  return (
    <div className="app-shell font-sans">
      <header className="app-header flex items-center justify-between">
        <div className="header-logo">
          <Activity className="header-logo-icon" />
          <div>
            <h1 className="text-xs font-semibold tracking-wide text-[var(--c-text-on-dark)] uppercase">systemOS</h1>
            <span className="header-subtitle">Swarm Command</span>
          </div>
        </div>

        <div className="flex-1 flex justify-center">
          <GeminiCommandBar onSendToPlanner={handleSendToPlanner} isRefining={isAnalyzing} />
        </div>

        <div className="header-right">
          <span className="header-user">OPERATOR: szmyt</span>
          <span className="header-status-dot"></span>
          <button onClick={() => setTheme(prev => prev === 'light' ? 'dark' : 'light')}
            className="theme-toggle" title={`Switch to ${theme === 'light' ? 'Dark' : 'Light'} Mode`} style={{ marginRight: '4px' }}>
            {theme === 'light' ? <Moon className="w-3.5 h-3.5" /> : <Sun className="w-3.5 h-3.5" />}
          </button>
          <button onClick={() => fetchData()} disabled={isRefreshing} className="theme-toggle" title="Refresh Ledger">
            <RefreshCw className={`w-3.5 h-3.5 ${isRefreshing ? 'animate-spin' : ''}`} />
          </button>
        </div>
      </header>

      <div className="app-body">
        <aside className="app-sidebar">
          <nav className="flex-1 space-y-1">
            <div className="sidebar-section-label">Command Deck</div>
            {navBtn('overview',   <Server className="w-4 h-4" />,        'Fleet Command')}
            {navBtn('tasks',      <Database className="w-4 h-4" />,      `Queue Ledger (${tasks.length})`)}
            {navBtn('plandev',    <Map className="w-4 h-4" />,           `Plan Dev (${plans.length || '…'})`)}

            <div className="sidebar-divider"></div>
            <div className="sidebar-section-label">Configuration</div>
            {navBtn('consoles',   <TerminalSquare className="w-4 h-4" />, `Live Consoles (${nodes.length})`)}
            {navBtn('categories', <Sliders className="w-4 h-4" />,       'Categories')}
            {navBtn('soul',       <Terminal className="w-4 h-4" />,      'Agent Soul Editor')}
            {navBtn('overrides',  <AlertTriangle className="w-4 h-4" />, 'Overrides')}
            <div className="sidebar-divider"></div>
            <div className="sidebar-section-label">Hermes Intelligence</div>
            {navBtn('skills',        <BookMarked className="w-4 h-4" />,    `Skills (${hermesSkills.length || '…'})`)}
            {navBtn('sessions',      <MessageSquare className="w-4 h-4" />, 'Sessions')}
            {navBtn('hermesplugins', <Package className="w-4 h-4" />,       `Plugins (${hermesPlugins.length || '...'})`)}

            <div className="sidebar-divider"></div>
            <div className="sidebar-section-label">Project Canvases</div>
            {navBtn('health',    <Activity className="w-4 h-4" />,      'Health Canvas')}
            {navBtn('instagram', <Camera className="w-4 h-4" />,        'Instagram Canvas')}
          </nav>
          <div className="sidebar-footer">
            <span>v2.4 (Forest)</span>
            <span className="text-success">● Operational</span>
          </div>
        </aside>

        <main className="app-main">
          <div className="page-content">
            {error && (
              <div className="alert-error">
                <AlertTriangle className="w-5 h-5 flex-shrink-0" />
                <span>{error}</span>
              </div>
            )}

            {activeTab === 'overview' && (
              <OverviewTab nodes={nodes} tasks={tasks} queueDepths={queueDepths} setSelectedTask={setSelectedTask} />
            )}
            {activeTab === 'tasks' && (
              <TasksTab tasks={tasks} setSelectedTask={setSelectedTask} onKill={handleKillTask} onRequeue={handleRequeueTask} onBump={handleBumpPriority} />
            )}
            {activeTab === 'consoles' && (
              <ConsolesTab nodes={nodes} tasks={tasks} nodeLogs={nodeLogs} />
            )}
            {activeTab === 'categories' && (
              <CategoriesTab categories={categories} onSave={handleSaveCategory} />
            )}
            {activeTab === 'soul' && (
              <SoulTab soulContent={soulContent} setSoulContent={setSoulContent} soulPath={soulPath} soulStatus={soulStatus} isSavingSoul={isSavingSoul} onSave={handleSaveSoul} />
            )}
            {activeTab === 'skills' && (
              <SkillsTab
                hermesSkills={hermesSkills} selectedSkill={selectedSkill}
                skillSearch={skillSearch} setSkillSearch={setSkillSearch}
                skillBody={skillBody} onRefresh={fetchHermesSkills} onSelectSkill={handleSkillSelect}
              />
            )}
            {activeTab === 'sessions' && (
              <SessionsTab hermesSessions={hermesSessions} onRefresh={fetchHermesSessions} />
            )}
             {activeTab === 'hermesplugins' && (
              <HermesPluginsTab hermesPlugins={hermesPlugins} onRefresh={fetchHermesPlugins} />
            )}
            {activeTab === 'health' && (
              <HealthTab />
            )}
            {activeTab === 'instagram' && (
              <InstagramTab />
            )}
            {activeTab === 'plandev' && (
              <PlanDevTab
                plans={plans} activePlan={activePlan} setActivePlan={setActivePlan}
                planNewPrompt={planNewPrompt} setPlanNewPrompt={setPlanNewPrompt}
                isAnalyzing={isAnalyzing} isGenerating={isGenerating}
                enhancingPhaseId={enhancingPhaseId} isQueuingPlan={isQueuingPlan} planQueueStatus={planQueueStatus}
                projects={projects} selectedProjectId={selectedProjectId} setSelectedProjectId={setSelectedProjectId}
                onFetchPlans={fetchPlans} onAnalyze={handleAnalyzePlan} onGenerate={handleGeneratePlan}
                onEnhancePhase={handleEnhancePhase} onQueuePlan={handleQueuePlan} onDeletePlan={handleDeletePlan}
                onUpdatePhase={updateActivePlanPhase} onMovePhase={moveActivePlanPhase}
                onDeletePhase={deleteActivePlanPhase} onAddPhase={addActivePlanPhase}
                onNavigateToTasks={() => setActiveTab('tasks')}
              />
            )}
            {activeTab === 'overrides' && (
              <OverridesTab queueDepths={queueDepths} hubUrl={hubUrl} />
            )}
          </div>
        </main>
      </div>

      {/* ── Task Inspector Drawer ────────────────────────────────────────────── */}
      {selectedTask && (
        <div className="task-drawer">
          <div className="drawer-header">
            <div className="text-left font-mono">
              <span className="drawer-label">Task Inspector</span>
              <h3 className="drawer-id">{selectedTask.id}</h3>
            </div>
            <button onClick={() => setSelectedTask(null)} className="btn btn-secondary btn-sm btn-icon">
              <X className="w-4 h-4" />
            </button>
          </div>

          <div className="drawer-body">
            <div className="drawer-section">
              <div className="drawer-props">
                <div>
                  <span className="drawer-prop-label block">Status:</span>
                  <div className="mt-1">{getStatusBadge(selectedTask.status)}</div>
                </div>
                <div>
                  <span className="drawer-prop-label block">Priority:</span>
                  <span className="drawer-prop-val block mt-1 font-bold">{selectedTask.priority} / 100</span>
                </div>
                <div>
                  <span className="drawer-prop-label block">Hardware Requirement:</span>
                  <div className="mt-1">{getCapBadge(selectedTask.hardware_req)}</div>
                </div>
                <div>
                  <span className="drawer-prop-label block">Node Worker:</span>
                  <span className="drawer-prop-val mono block mt-1">{selectedTask.node_id || 'In Queue'}</span>
                </div>
              </div>
            </div>

            {(selectedTask.total_tokens || 0) > 0 && (
              <div className="drawer-section">
                <span className="drawer-section-label block">Token Balance Sheet</span>
                <div className="token-sheet">
                  <div className="token-row">
                    <span>Prompt: <strong>{selectedTask.prompt_tokens?.toLocaleString()}</strong></span>
                    <span>Completion: <strong className="success">{selectedTask.completion_tokens?.toLocaleString()}</strong></span>
                  </div>
                  <div className="token-bar">
                    <div style={{ width: `${(selectedTask.prompt_tokens || 0) / selectedTask.total_tokens! * 100}%` }} className="token-bar-prompt" />
                    <div style={{ width: `${(selectedTask.completion_tokens || 0) / selectedTask.total_tokens! * 100}%` }} className="token-bar-completion" />
                  </div>
                  <div className="pt-2 border-t border-[var(--c-card-border)] flex justify-between text-muted">
                    <span>Total: <strong>{selectedTask.total_tokens!.toLocaleString()}</strong></span>
                    <span>Speed: <strong className="speed">{selectedTask.tokens_per_sec?.toFixed(1)} t/s</strong></span>
                    <span>Time: <strong className="time">{((selectedTask.duration_ms || 0) / 1000).toFixed(1)}s</strong></span>
                  </div>
                </div>
              </div>
            )}

            {isHermesTask && (
              <div className="drawer-section">
                <div className="hermes-panel space-y-3">
                  <div className="hermes-header">
                    <div className="flex-center gap-sm">
                      <Terminal className="w-4 h-4 animate-pulse" />
                      <span>HERMES AGENT STREAM</span>
                    </div>
                    <span className="text-[10px]">LIVE</span>
                  </div>
                  <div className="hermes-memories text-left">
                    <span className="hermes-memories-label">Skills Deployed:</span>
                    <div className="flex flex-wrap gap-1">
                      {Array.from(new Set(hermesLogs.map((l: any) => l.action).filter(Boolean))).map((action: any) => (
                        <span key={action} className="badge badge-hw flex items-center gap-1">
                          <span className="w-1 h-1 rounded-full bg-[var(--c-success)] animate-pulse"></span>
                          {action}
                        </span>
                      ))}
                      {Array.from(new Set(hermesLogs.map((l: any) => l.action).filter(Boolean))).length === 0 && (
                        <span className="cell-muted italic text-[10px]">None yet</span>
                      )}
                    </div>
                  </div>
                  {hermesMemories.length > 0 && (
                    <div className="hermes-memories text-left">
                      <span className="hermes-memories-label">Memory Context:</span>
                      <ul className="list-disc list-inside space-y-1 text-[11px] text-[var(--c-success)]">
                        {hermesMemories.map((m, i) => <li key={i} className="truncate">{m}</li>)}
                      </ul>
                    </div>
                  )}
                  <div className="space-y-4 max-h-80 overflow-y-auto pr-1 text-left font-mono">
                    {hermesLogs.map((log: any, idx: number) => {
                      const tm = log.thought?.match(/<thought>([\s\S]*?)<\/thought>/);
                      return (
                        <div key={idx} className="hermes-step">
                          <div className="hermes-step-label">
                            <span className="font-bold flex items-center gap-1.5">{getStepIcon(log.action)} STEP {idx + 1} — {log.action?.toUpperCase()}</span>
                            <span>{new Date(log.timestamp).toLocaleTimeString()}</span>
                          </div>
                          <div className="hermes-thought">
                            <span className="hermes-thought-label">Thought:</span>
                            {tm ? tm[1] : log.thought}
                          </div>
                          <div className="hermes-action">
                            <span className="hermes-action-badge">{log.action}</span>
                            <span className="hermes-action-detail">{log.detail}</span>
                          </div>
                        </div>
                      );
                    })}
                    {hermesLogs.length === 0 && (
                      <div className="empty-state py-8">
                        {selectedTask.status === 'RUNNING' ? 'Initializing…' : 'Awaiting worker…'}
                      </div>
                    )}
                  </div>
                </div>
              </div>
            )}

            {selectedTask.project_category === 'web_designer' && selectedTask.status === 'COMPLETED' && (() => {
              let code = ''; let vaultFiles: string[] = [];
              try {
                const r = typeof selectedTask.results === 'string' ? JSON.parse(selectedTask.results) : selectedTask.results;
                code = (r as any)?.code || '';
                vaultFiles = (r as any)?.vault_files_used || [];
              } catch {}
              return code ? (
                <div className="drawer-section space-y-3">
                  <div className="flex items-center justify-between">
                    <span className="drawer-section-label">Generated UI Code</span>
                    <button onClick={() => navigator.clipboard.writeText(code)} className="btn btn-secondary btn-sm" title="Copy App.tsx to clipboard">Copy TSX</button>
                  </div>
                  {vaultFiles.length > 0 && (
                    <div className="flex flex-wrap gap-1">
                      {vaultFiles.map(f => <span key={f} className="badge badge-hw">{f}</span>)}
                    </div>
                  )}
                  <pre className="code-block text-[10px] max-h-72 overflow-y-auto leading-relaxed">
                    {code.slice(0, 2000)}{code.length > 2000 ? '\n\n… (copy to see full file)' : ''}
                  </pre>
                </div>
              ) : null;
            })()}

            {selectedTask.error_log && (
              <div className="space-y-2 text-left">
                <span className="text-[10px] font-mono text-[var(--c-error)] font-bold block uppercase tracking-wider">Error:</span>
                <div className="p-4 bg-[var(--c-error)]/10 border border-[var(--c-error)]/30 text-[var(--c-error)] rounded-lg text-[10px] font-mono whitespace-pre-wrap leading-relaxed">
                  {selectedTask.error_log}
                </div>
              </div>
            )}
          </div>

          <div className="drawer-footer">
            {(selectedTask.status === 'PENDING' || selectedTask.status === 'RUNNING' || selectedTask.status === 'LOCKED') && (
              <button onClick={() => { handleKillTask(selectedTask.id); setSelectedTask(null); }} className="btn btn-danger flex-1">
                <X className="w-4 h-4" /> Kill Task
              </button>
            )}
            {(selectedTask.status === 'FAILED' || selectedTask.status === 'BLOCKED') && (
              <button onClick={() => handleRequeueTask(selectedTask.id)} className="btn btn-secondary flex-1">
                <RefreshCw className="w-4 h-4" /> Requeue Task
              </button>
            )}
            {selectedTask.status === 'PENDING' && (
              <button onClick={() => handleBumpPriority(selectedTask.id)} className="btn btn-secondary flex-1">
                <ArrowUp className="w-4 h-4" /> Bump Priority
              </button>
            )}
            <button onClick={() => setSelectedTask(null)} className="btn btn-primary px-8">Close</button>
          </div>
        </div>
      )}
    </div>
  );
}
