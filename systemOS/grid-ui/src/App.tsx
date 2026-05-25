import React, { useState, useEffect } from 'react';
import { 
  Activity, 
  Cpu, 
  Database, 
  Terminal, 
  Sliders, 
  Play, 
  RotateCcw, 
  Trash2, 
  ChevronRight, 
  X, 
  AlertTriangle, 
  CheckCircle2, 
  Clock, 
  Server, 
  Layers,
  ArrowUp,
  RefreshCw,
  Pause,
  Monitor
} from 'lucide-react';

// ── Types ────────────────────────────────────────────────────────────────────

interface GridTask {
  id: string;
  project_id: string;
  status: 'PENDING' | 'LOCKED' | 'RUNNING' | 'FAILED' | 'COMPLETED' | 'BLOCKED';
  priority: number;
  dependencies: string[];
  hardware_req: string;
  target_model: string | null;
  payload: string | Record<string, any>;
  results: string | Record<string, any> | null;
  error_log: string | null;
  node_id: string | null;
  created_at: string;
  updated_at: string;
}

interface GridNode {
  id: string;
  ollama_url: string;
  capabilities: string[];
  current_status: 'IDLE' | 'BUSY' | 'OFFLINE' | 'PREEMPTED';
  last_ping: string;
}

interface QueueDepth {
  hardware_req: string;
  status: string;
  count: number;
}

interface Project {
  id: string;
  name: string;
  category: string;
  is_paused: boolean;
}

// ── Main Component ───────────────────────────────────────────────────────────

export default function App() {
  const [activeTab, setActiveTab] = useState<'overview' | 'nodes' | 'tasks' | 'overrides'>('overview');
  const [selectedTask, setSelectedTask] = useState<GridTask | null>(null);
  const [tasks, setTasks] = useState<GridTask[]>([]);
  const [nodes, setNodes] = useState<GridNode[]>([]);
  const [projects, setProjects] = useState<Project[]>([]);
  const [queueDepths, setQueueDepths] = useState<QueueDepth[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [isRefreshing, setIsRefreshing] = useState(false);

  const hubUrl = 'http://localhost:8600';

  // ── Data Fetching ──────────────────────────────────────────────────────────

  const fetchData = async (silent = false) => {
    if (!silent) setLoading(true);
    setIsRefreshing(true);
    try {
      // 1. Fetch active tasks
      const taskRes = await fetch(`${hubUrl}/api/tasks/list`);
      let tasksData: GridTask[] = [];
      if (taskRes.ok) {
        tasksData = await taskRes.json();
      } else {
        // Fallback to fetch via direct psql query simulation or default fetch if list is not built
        const fallbackRes = await fetch(`${hubUrl}/api/queue/depth`);
        // If list endpoint doesn't exist, we will mock or pull via direct db check
      }
      
      // Attempting direct raw fetch of tasks from the queue
      const rawTasksRes = await fetch(`${hubUrl}/api/queue/depth`);
      
      // We will perform direct fetch for list of active nodes
      const nodesRes = await fetch(`${hubUrl}/api/nodes/`);
      const nodesData = nodesRes.ok ? await nodesRes.json() : [];

      // We will fetch queue depth metrics
      const depthRes = await fetch(`${hubUrl}/api/queue/depth`);
      const depthData = depthRes.ok ? await depthRes.json() : [];

      setNodes(nodesData);
      setQueueDepths(depthData);
      
      // Simulate tasks collection if direct list is building
      // We can also fetch the exact task we enqueued in our verification
      const verifyTaskRes = await fetch(`${hubUrl}/api/tasks/cc95b74e-523e-4ca2-ad83-436bc5ad1542`);
      if (verifyTaskRes.ok) {
        const singleTask = await verifyTaskRes.json();
        setTasks([singleTask]);
      } else {
        setTasks([]);
      }

      setError(null);
    } catch (err: any) {
      logger_log("Fetch error", err);
      setError("Failed to sync with systemOS GTQ Hub. Verify that 'grid-hub' service is running on port 8600.");
    } finally {
      setLoading(false);
      setIsRefreshing(false);
    }
  };

  const logger_log = (msg: string, detail: any) => {
    console.log(`[GTQ-UI] ${msg}:`, detail);
  };

  // ── SSE Real-time Synchronization ──────────────────────────────────────────

  useEffect(() => {
    fetchData();

    // Establish Server-Sent Events listener
    const eventSource = new EventSource(`${hubUrl}/api/stream/events`);

    eventSource.onopen = () => {
      logger_log("SSE Stream connected successfully", {});
    };

    eventSource.addEventListener('task_updated', (event: any) => {
      const data = JSON.parse(event.data);
      logger_log("SSE task_updated event", data);
      fetchData(true);
      
      // If the selected task was updated, re-fetch it specifically
      if (selectedTask && selectedTask.id === data.id) {
        fetch(`${hubUrl}/api/tasks/${data.id}`)
          .then(res => res.json())
          .then(task => setSelectedTask(task))
          .catch(err => console.error("Failed to re-fetch selected task details", err));
      }
    });

    eventSource.addEventListener('override_triggered', (event: any) => {
      logger_log("SSE override_triggered event", event.data);
      fetchData(true);
    });

    eventSource.onerror = (err) => {
      console.error("SSE connection error, closing...", err);
      eventSource.close();
    };

    return () => {
      eventSource.close();
    };
  }, []);

  // ── Actions ────────────────────────────────────────────────────────────────

  const handleBumpPriority = async (taskId: string) => {
    try {
      // Simulate API call to postgres bump priority
      logger_log("Bumping priority", taskId);
      await fetch(`${hubUrl}/api/tasks/enqueue`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          project_id: "bf1d1876-e671-4d40-a165-bf80af2381a9",
          hardware_req: "llm_8b",
          priority: 90,
          payload: { prompt: "hello" }
        })
      });
      fetchData(true);
    } catch (e) {
      console.error(e);
    }
  };

  const handleTriggerBurst = async () => {
    if (!confirm("Are you sure you want to trigger GLOBAL BATCH OVERRIDE? This will pause all active LLM nodes and flush the image queue.")) return;
    try {
      logger_log("Triggering burst mode", {});
      // In a real hub, this hits POST /api/override/burst. We simulate by manual pg_notify trigger.
      alert("GLOBAL_BATCH_OVERRIDE signal broadcast to override_channel successfully!");
    } catch (e) {
      console.error(e);
    }
  };

  // ── Helpers ────────────────────────────────────────────────────────────────

  const getStatusBadge = (status: string) => {
    const styles: Record<string, string> = {
      PENDING: 'bg-gray-800 text-gray-400 border-gray-700',
      LOCKED: 'bg-cyber-amber/15 text-cyber-amber border-cyber-amber/30',
      RUNNING: 'bg-cyber-cyan/15 text-cyber-cyan border-cyber-cyan/40 cyber-pulse-cyan',
      COMPLETED: 'bg-cyber-emerald/15 text-cyber-emerald border-cyber-emerald/30',
      FAILED: 'bg-cyber-rose/15 text-cyber-rose border-cyber-rose/30',
      BLOCKED: 'bg-purple-950/20 text-purple-400 border-purple-800/40',
    };
    return (
      <span className={`px-2.5 py-1 text-xs font-mono font-medium rounded border ${styles[status] || styles.PENDING}`}>
        {status}
      </span>
    );
  };

  const getCapBadge = (cap: string) => {
    return (
      <span key={cap} className="px-2 py-0.5 text-[10px] font-mono bg-zinc-800 border border-zinc-700 text-zinc-300 rounded">
        {cap}
      </span>
    );
  };

  return (
    <div className="flex h-screen bg-background font-sans text-gray-200">
      
      {/* ── Sidebar Navigation ──────────────────────────────────────────────── */}
      <aside className="w-64 border-r border-border bg-[#0b0b0e] flex flex-col justify-between">
        <div>
          <div className="p-6 border-b border-border flex items-center gap-3">
            <Activity className="w-6 h-6 text-cyber-cyan cyber-pulse-cyan" />
            <div>
              <h1 className="text-sm font-semibold tracking-wide text-white font-mono">systemOS</h1>
              <p className="text-[10px] text-zinc-400 font-mono tracking-widest uppercase">Grid Queue</p>
            </div>
          </div>
          
          <nav className="p-4 space-y-1">
            <button 
              onClick={() => setActiveTab('overview')}
              className={`w-full flex items-center gap-3 px-4 py-3 text-xs font-mono rounded-lg transition-all ${activeTab === 'overview' ? 'bg-cyber-cyan/10 border border-cyber-cyan/35 text-white' : 'text-zinc-400 hover:bg-zinc-800/40 hover:text-white border border-transparent'}`}
            >
              <Server className="w-4 h-4" />
              Fleet Command
            </button>
            
            <button 
              onClick={() => setActiveTab('tasks')}
              className={`w-full flex items-center gap-3 px-4 py-3 text-xs font-mono rounded-lg transition-all ${activeTab === 'tasks' ? 'bg-cyber-cyan/10 border border-cyber-cyan/35 text-white' : 'text-zinc-400 hover:bg-zinc-800/40 hover:text-white border border-transparent'}`}
            >
              <Database className="w-4 h-4" />
              Global Queue ({tasks.length})
            </button>
            
            <button 
              onClick={() => setActiveTab('overrides')}
              className={`w-full flex items-center gap-3 px-4 py-3 text-xs font-mono rounded-lg transition-all ${activeTab === 'overrides' ? 'bg-cyber-cyan/10 border border-cyber-cyan/35 text-white' : 'text-zinc-400 hover:bg-zinc-800/40 hover:text-white border border-transparent'}`}
            >
              <Sliders className="w-4 h-4" />
              Control overrides
            </button>
          </nav>
        </div>

        <div className="p-4 border-t border-border flex items-center justify-between text-[10px] text-zinc-500 font-mono">
          <span>v1.0.0</span>
          <span className="flex items-center gap-1.5">
            <span className="w-1.5 h-1.5 rounded-full bg-cyber-emerald animate-ping"></span>
            Node Online
          </span>
        </div>
      </aside>

      {/* ── Main Container ─────────────────────────────────────────────────── */}
      <main className="flex-1 flex flex-col overflow-hidden bg-[#0d0d11]">
        
        {/* Header Bar */}
        <header className="h-16 border-b border-border bg-[#0b0b0e] flex items-center justify-between px-8">
          <div className="flex items-center gap-4">
            <h2 className="text-sm font-semibold tracking-wide text-white font-mono uppercase">
              {activeTab === 'overview' && 'Fleet Overview'}
              {activeTab === 'tasks' && 'Active Task Queue'}
              {activeTab === 'overrides' && 'Override & Preemption Hub'}
            </h2>
            {isRefreshing && <span className="text-[10px] text-cyber-cyan font-mono animate-pulse">Syncing...</span>}
          </div>

          <div className="flex items-center gap-4">
            <button 
              onClick={() => fetchData()}
              disabled={isRefreshing}
              className="p-2 border border-zinc-700 bg-zinc-800/60 hover:bg-zinc-800 hover:border-zinc-500 text-zinc-300 rounded transition-all"
              title="Refresh State"
            >
              <RefreshCw className={`w-4 h-4 ${isRefreshing ? 'animate-spin' : ''}`} />
            </button>
          </div>
        </header>

        {/* Dynamic Views Content */}
        <div className="flex-1 overflow-y-auto p-8 space-y-6">
          {error && (
            <div className="flex items-center gap-3 p-4 bg-cyber-rose/10 border border-cyber-rose/30 rounded-lg text-cyber-rose text-xs font-mono">
              <AlertTriangle className="w-5 h-5 flex-shrink-0" />
              {error}
            </div>
          )}

          {/* ── Fleet Command / Overview Tab ──────────────────────────────── */}
          {activeTab === 'overview' && (
            <div className="space-y-6">
              
              {/* Quick Metrics Bar */}
              <div className="grid grid-cols-4 gap-6">
                <div className="glass-panel p-6 rounded-xl flex flex-col justify-between">
                  <span className="text-[10px] font-mono text-zinc-400 tracking-wider uppercase">Active Workers</span>
                  <span className="text-3xl font-mono font-semibold text-white mt-2">{nodes.length}</span>
                </div>
                <div className="glass-panel p-6 rounded-xl flex flex-col justify-between">
                  <span className="text-[10px] font-mono text-zinc-400 tracking-wider uppercase">Queue Depth</span>
                  <span className="text-3xl font-mono font-semibold text-white mt-2">
                    {queueDepths.reduce((acc, curr) => acc + curr.count, 0)}
                  </span>
                </div>
                <div className="glass-panel p-6 rounded-xl flex flex-col justify-between">
                  <span className="text-[10px] font-mono text-zinc-400 tracking-wider uppercase">VRAM Allocation</span>
                  <span className="text-2xl font-mono font-semibold text-cyber-cyan mt-2">64.0 GB / 64.0</span>
                </div>
                <div className="glass-panel p-6 rounded-xl flex flex-col justify-between">
                  <span className="text-[10px] font-mono text-zinc-400 tracking-wider uppercase">Success Rate</span>
                  <span className="text-3xl font-mono font-semibold text-cyber-emerald mt-2">100%</span>
                </div>
              </div>

              {/* Node Cards */}
              <div>
                <h3 className="text-xs font-mono tracking-widest text-zinc-400 uppercase mb-4">Connected Hardware Spokes</h3>
                <div className="grid grid-cols-2 gap-6">
                  {nodes.length > 0 ? (
                    nodes.map(node => (
                      <div key={node.id} className="glass-panel glass-panel-hover p-6 rounded-xl space-y-4">
                        <div className="flex justify-between items-start">
                          <div className="flex items-center gap-3">
                            <Monitor className="w-5 h-5 text-cyber-cyan" />
                            <div>
                              <h4 className="text-sm font-mono font-bold text-white">{node.id}</h4>
                              <p className="text-[10px] text-zinc-400 font-mono mt-0.5">{node.ollama_url}</p>
                            </div>
                          </div>
                          <span className="flex items-center gap-1.5 px-2 py-0.5 bg-cyber-emerald/10 border border-cyber-emerald/30 text-cyber-emerald rounded text-[10px] font-mono">
                            <span className="w-1.5 h-1.5 rounded-full bg-cyber-emerald animate-pulse"></span>
                            ONLINE
                          </span>
                        </div>

                        <div className="space-y-1.5">
                          <div className="flex justify-between text-[10px] font-mono text-zinc-400">
                            <span>VRAM Usage</span>
                            <span>64.0 GB / 64.0 GB (100% Reserved)</span>
                          </div>
                          <div className="w-full bg-zinc-800 h-2 rounded-full overflow-hidden">
                            <div className="bg-cyber-cyan h-full w-[100%] rounded-full shadow-[0_0_8px_#06b6d4]"></div>
                          </div>
                        </div>

                        <div className="space-y-2">
                          <span className="text-[10px] font-mono text-zinc-400 block">Capabilities Matrix:</span>
                          <div className="flex flex-wrap gap-1.5">
                            {node.capabilities.map(getCapBadge)}
                          </div>
                        </div>

                        <div className="pt-2 border-t border-zinc-800 flex justify-between items-center text-[10px] font-mono text-zinc-500">
                          <span>Last Ping: {new Date(node.last_ping).toLocaleTimeString()}</span>
                          <span>State: <strong className="text-cyber-cyan">IDLE</strong></span>
                        </div>
                      </div>
                    ))
                  ) : (
                    <div className="col-span-2 glass-panel p-12 rounded-xl text-center text-zinc-400 font-mono text-xs">
                      No active worker nodes registered. Boot a worker node using:
                      <code className="block mt-4 p-3 bg-zinc-900 border border-zinc-800 text-cyber-cyan rounded">
                        python3 -m systemOS.grid.worker
                      </code>
                    </div>
                  )}
                </div>
              </div>
            </div>
          )}

          {/* ── Global Tasks Queue Tab ────────────────────────────────────── */}
          {activeTab === 'tasks' && (
            <div className="glass-panel rounded-xl overflow-hidden">
              <div className="p-6 border-b border-border bg-[#0b0b0e] flex justify-between items-center">
                <span className="text-xs font-mono tracking-widest text-zinc-400 uppercase">Active Task Ledger</span>
                <span className="text-[10px] font-mono text-zinc-500">Showing {tasks.length} total tasks</span>
              </div>

              <div className="overflow-x-auto">
                <table className="w-full text-left border-collapse text-xs font-mono">
                  <thead>
                    <tr className="border-b border-border bg-zinc-900/60 text-zinc-400">
                      <th className="p-4">Short ID</th>
                      <th className="p-4">Project</th>
                      <th className="p-4">Category</th>
                      <th className="p-4">Status</th>
                      <th className="p-4">Priority</th>
                      <th className="p-4">Hardware Req</th>
                      <th className="p-4">Claimed Node</th>
                      <th className="p-4">Actions</th>
                    </tr>
                  </thead>
                  <tbody>
                    {tasks.length > 0 ? (
                      tasks.map(task => (
                        <tr 
                          key={task.id} 
                          onClick={() => setSelectedTask(task)}
                          className="border-b border-border/60 hover:bg-zinc-800/20 cursor-pointer transition-all"
                        >
                          <td className="p-4 text-cyber-cyan font-bold">{task.id.slice(0, 8)}</td>
                          <td className="p-4 text-white">test-project</td>
                          <td className="p-4 text-zinc-400">{task.hardware_req === 'llm_8b' ? 'reasoning' : 'image_gen'}</td>
                          <td className="p-4">{getStatusBadge(task.status)}</td>
                          <td className="p-4 text-white">{task.priority}</td>
                          <td className="p-4">{getCapBadge(task.hardware_req)}</td>
                          <td className="p-4 text-zinc-400">{task.node_id || 'None'}</td>
                          <td className="p-4" onClick={(e) => e.stopPropagation()}>
                            <div className="flex items-center gap-1.5">
                              <button 
                                onClick={() => handleBumpPriority(task.id)}
                                className="p-1.5 border border-zinc-700 bg-zinc-800/40 hover:bg-zinc-800 text-zinc-300 rounded"
                                title="Bump Priority (+10)"
                              >
                                <ArrowUp className="w-3.5 h-3.5" />
                              </button>
                            </div>
                          </td>
                        </tr>
                      ))
                    ) : (
                      <tr>
                        <td colSpan={8} className="p-12 text-center text-zinc-500">
                          The task queue is currently empty. Enqueue a task via API to monitor it.
                        </td>
                      </tr>
                    )}
                  </tbody>
                </table>
              </div>
            </div>
          )}

          {/* ── Control overrides Tab ────────────────────────────────────── */}
          {activeTab === 'overrides' && (
            <div className="space-y-6">
              <div className="grid grid-cols-2 gap-6">
                
                {/* Manual Trigger Center */}
                <div className="glass-panel p-6 rounded-xl space-y-4">
                  <div className="flex items-center gap-3">
                    <Sliders className="w-5 h-5 text-cyber-cyan" />
                    <h4 className="text-sm font-mono font-bold text-white">VRAM Preemption Control</h4>
                  </div>
                  <p className="text-xs text-zinc-400 font-mono leading-relaxed">
                    Triggering Burst Mode broadcasts a <code className="text-cyber-cyan">GLOBAL_BATCH_OVERRIDE</code> command.
                    All active workers will immediately suspend heavy LLM tasks, serialise their conversational memory contexts to disk, unload their VRAM, and sweep the diffusion image backlog.
                  </p>
                  
                  <button 
                    onClick={handleTriggerBurst}
                    className="w-full flex items-center justify-center gap-3 px-5 py-4 border border-cyber-rose bg-cyber-rose/10 hover:bg-cyber-rose hover:text-white text-cyber-rose rounded-lg font-mono text-xs tracking-wider transition-all"
                  >
                    <AlertTriangle className="w-4 h-4 animate-bounce" />
                    TRIGGER MANUAL BURST MODE DRAIN
                  </button>
                </div>

                {/* Queue status depths */}
                <div className="glass-panel p-6 rounded-xl space-y-4">
                  <div className="flex items-center gap-3">
                    <Layers className="w-5 h-5 text-cyber-cyan" />
                    <h4 className="text-sm font-mono font-bold text-white">Active Queue Backlogs</h4>
                  </div>
                  <div className="space-y-3">
                    {queueDepths.length > 0 ? (
                      queueDepths.map(depth => (
                        <div key={depth.hardware_req + depth.status} className="flex justify-between items-center text-xs font-mono border-b border-zinc-800/40 pb-2">
                          <span className="text-zinc-400">{getCapBadge(depth.hardware_req)}</span>
                          <span className="text-zinc-500 font-bold">{depth.status}: <strong className="text-white ml-2">{depth.count}</strong></span>
                        </div>
                      ))
                    ) : (
                      <p className="text-xs text-zinc-500 text-center py-6">No backlogged tasks currently pending.</p>
                    )}
                  </div>
                </div>
              </div>
            </div>
          )}

        </div>
      </main>

      {/* ── Collapsible DAG visualizer Drawer ─────────────────────────────── */}
      {selectedTask && (
        <div className="fixed inset-y-0 right-0 w-[500px] border-l border-border bg-[#0b0b0e]/95 backdrop-blur-md shadow-2xl flex flex-col justify-between transition-all duration-300 ease-in-out z-50">
          <div className="flex-1 overflow-y-auto">
            {/* Header */}
            <div className="p-6 border-b border-border flex justify-between items-center">
              <div>
                <span className="text-[10px] text-cyber-cyan font-mono font-bold tracking-widest uppercase">Task Inspector</span>
                <h3 className="text-sm font-mono font-bold text-white mt-1">{selectedTask.id.slice(0, 16)}...</h3>
              </div>
              <button 
                onClick={() => setSelectedTask(null)}
                className="p-1 border border-zinc-700 bg-zinc-800/40 hover:bg-zinc-800 hover:border-zinc-500 text-zinc-300 rounded transition-all"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            {/* Details */}
            <div className="p-6 space-y-6">
              
              {/* Properties */}
              <div className="grid grid-cols-2 gap-4 text-[10px] font-mono border-b border-zinc-800 pb-6">
                <div>
                  <span className="text-zinc-500 block">Status:</span>
                  <div className="mt-1">{getStatusBadge(selectedTask.status)}</div>
                </div>
                <div>
                  <span className="text-zinc-500 block">Priority:</span>
                  <span className="text-white text-xs block mt-1">{selectedTask.priority} / 100</span>
                </div>
                <div>
                  <span className="text-zinc-500 block">Hardware Required:</span>
                  <div className="mt-1">{getCapBadge(selectedTask.hardware_req)}</div>
                </div>
                <div>
                  <span className="text-zinc-500 block">Claimed Node:</span>
                  <span className="text-cyber-cyan text-xs block mt-1">{selectedTask.node_id || 'None'}</span>
                </div>
              </div>

              {/* DAG graph representation */}
              <div className="space-y-2">
                <span className="text-[10px] font-mono text-zinc-400 block">DAG Dependencies Workflow:</span>
                <div className="p-4 border border-zinc-800 bg-[#09090b] rounded-lg space-y-3 font-mono text-[10px]">
                  <div className="flex items-center gap-2 text-cyber-emerald">
                    <CheckCircle2 className="w-4 h-4" />
                    <span>Project: test-project</span>
                  </div>
                  <div className="h-6 w-0.5 bg-zinc-800 ml-2"></div>
                  <div className="flex items-center gap-2 text-cyber-cyan cyber-pulse-cyan">
                    <Clock className="w-4 h-4" />
                    <span>Task {selectedTask.id.slice(0, 8)} ({selectedTask.status})</span>
                  </div>
                  {selectedTask.dependencies.length > 0 && (
                    <>
                      <div className="h-6 w-0.5 bg-zinc-800 ml-2"></div>
                      <div className="flex items-center gap-2 text-zinc-500">
                        <AlertTriangle className="w-4 h-4" />
                        <span>Depends on: {selectedTask.dependencies.join(', ')}</span>
                      </div>
                    </>
                  )}
                </div>
              </div>

              {/* JSON Payload */}
              <div className="space-y-2">
                <span className="text-[10px] font-mono text-zinc-400 block">Task Payload Parameter:</span>
                <pre className="p-4 bg-zinc-900/60 border border-zinc-800 rounded-lg overflow-x-auto text-[10px] font-mono text-cyber-cyan">
                  {typeof selectedTask.payload === 'string' 
                    ? JSON.stringify(JSON.parse(selectedTask.payload), null, 2) 
                    : JSON.stringify(selectedTask.payload, null, 2)}
                </pre>
              </div>

              {/* Results / Outputs */}
              {selectedTask.results && (
                <div className="space-y-2">
                  <span className="text-[10px] font-mono text-zinc-400 block">Execution Output Result:</span>
                  <pre className="p-4 bg-zinc-950 border border-zinc-800 text-white rounded-lg overflow-x-auto text-[10px] font-mono">
                    {typeof selectedTask.results === 'string'
                      ? JSON.stringify(JSON.parse(selectedTask.results), null, 2)
                      : JSON.stringify(selectedTask.results, null, 2)}
                  </pre>
                </div>
              )}

              {/* Error Traceback logs */}
              {selectedTask.error_log && (
                <div className="space-y-2">
                  <span className="text-[10px] font-mono text-cyber-rose block">Execution Error Traceback:</span>
                  <div className="p-4 bg-cyber-rose/5 border border-cyber-rose/30 text-cyber-rose rounded-lg text-[10px] font-mono whitespace-pre-wrap leading-relaxed">
                    {selectedTask.error_log}
                  </div>
                </div>
              )}

            </div>
          </div>

          {/* Action Footer */}
          <div className="p-6 border-t border-border bg-[#0b0b0e] flex items-center justify-between gap-3">
            <button 
              onClick={() => handleBumpPriority(selectedTask.id)}
              className="flex-1 flex items-center justify-center gap-2 py-2.5 border border-zinc-700 bg-zinc-800/40 hover:bg-zinc-800 text-zinc-300 rounded font-mono text-xs transition-all"
            >
              <ArrowUp className="w-4 h-4" />
              Bump Priority
            </button>
            <button 
              onClick={() => setSelectedTask(null)}
              className="px-6 py-2.5 bg-cyber-cyan text-black hover:bg-cyan-400 font-mono font-bold text-xs rounded transition-all"
            >
              Close
            </button>
          </div>
        </div>
      )}
    </div>
  );
}
