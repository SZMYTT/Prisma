export interface HermesSkill {
  name: string;
  description: string;
  category: string;
  tools: string[];
  platforms: string[];
  file_path: string;
}

export interface HermesSession {
  id: string;
  title: string;
  created_at: string;
  message_count: number;
  model: string;
  file_path: string;
}

export interface HermesPlugin {
  name: string;
  version: string;
  kind: string;
  description: string;
  author: string;
  platforms: string[];
  provides_tools: string[];
  path: string;
}

export interface PlanPhase {
  id: string;
  title: string;
  description: string;
  steps: string[];
  tools: string[];
  hardware_req: string;
  notes: string;
  checked: boolean;
  estimated_minutes?: number;
}

export interface PlanClarification {
  id: string;
  question: string;
  hint?: string;
  answer: string;
}

export interface Plan {
  id: string;
  title: string | null;
  raw_prompt: string;
  status: string;
  task_type: string | null;
  clarifications: PlanClarification[];
  phases: PlanPhase[];
  metadata: { complexity?: string; suggested_tools?: string[]; suggested_skills?: string[] };
  project_id: string | null;
  queued_task_ids: string[];
  created_at: string;
  updated_at: string;
}

export interface PromptLabRun {
  id: string;
  rawPrompt: string;
  refinedPrompt: string;
  phases: Array<{ title: string; prompt: string; hardware_req: string }>;
  timestamp: Date;
  isExpanded: boolean;
}

export interface LogEntry {
  text: string;
  level: 'INFO' | 'SUCCESS' | 'WARNING' | 'ERROR';
  timestamp: string;
}

export interface GridTask {
  id: string;
  project_id: string;
  project_name?: string;
  project_category?: string;
  status: string;
  priority: number;
  dependencies: string[];
  hardware_req: string;
  target_model?: string;
  payload: Record<string, unknown>;
  results?: Record<string, unknown> | string | null;
  error_log?: string | null;
  node_id?: string | null;
  created_at: string;
  updated_at: string;
  total_tokens?: number | null;
  prompt_tokens?: number | null;
  completion_tokens?: number | null;
  tokens_per_sec?: number | null;
  duration_ms?: number | null;
}

export interface GridNode {
  id: string;
  ollama_url: string;
  capabilities: string[] | string;
  current_status: string;
  last_ping: string;
}

export interface QueueDepth {
  hardware_req: string;
  status: string;
  count: number;
}

export interface CategorySetting {
  category: string;
  system_prompt: string;
  affinity_hardware: string;
  max_retries: number;
  updated_at?: string;
}

export interface Project {
  id: string;
  name: string;
  category: string;
}
