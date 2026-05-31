import React, { useState } from 'react';
import { RefreshCw, Camera, Image, MessageSquare, Plus, Clock, Play } from 'lucide-react';

interface DraftPost {
  id: string;
  caption: string;
  imagePrompt: string;
  status: 'DRAFT' | 'APPROVED' | 'SCHEDULED' | 'PUBLISHED';
  scheduledTime: string;
}

export default function InstagramTab() {
  const [activeBrand, setActiveBrand] = useState<'candles' | 'auctions' | 'massage'>('candles');
  const [drafts, setDrafts] = useState<DraftPost[]>([
    {
      id: 'post_01',
      caption: 'Hand-poured beeswax candles to warm your home this spring. Crafted with 100% pure organic local honey wax. 🐝✨ #BeeswaxCandles #EtsyFinds #HomeDecor',
      imagePrompt: 'Minimalist high-end glass candle container with pure organic honeybees-wax candle lit on gold textured tray, soft cinematic lighting, warm forest gold grading',
      status: 'DRAFT',
      scheduledTime: '24 May 2026, 18:00'
    },
    {
      id: 'post_02',
      caption: 'Restoring warmth and ambience. The signature Forest Cream scent profile contains fresh pine needles, warm vanilla pods, and gold amber. 🌲🕯️ #NNLCandles #Handcrafted',
      imagePrompt: 'Luxurious aesthetic candle jars sitting on rough pine block, soft natural golden hour lighting, rich shadow details',
      status: 'APPROVED',
      scheduledTime: '25 May 2026, 20:00'
    }
  ]);

  const [newPrompt, setNewPrompt] = useState('');

  return (
    <div className="space-y-6 text-left">
      <div className="page-header">
        <div>
          <h2 className="page-title text-primary">Instagram Media Engine</h2>
          <p className="page-subtitle text-muted">Aesthetic multi-brand content compiler, visual asset builder, and scheduling queue.</p>
        </div>

        {/* Brand Selector */}
        <div className="flex gap-1.5 bg-[var(--c-input-bg)] p-1 rounded-lg border border-[var(--c-card-border)]">
          {[
            { id: 'candles', label: 'NNL Candles' },
            { id: 'auctions', label: 'Car Auctions' },
            { id: 'massage', label: 'Massage Clinic' }
          ].map(b => (
            <button
              key={b.id}
              onClick={() => setActiveBrand(b.id as any)}
              className={`px-3 py-1.5 rounded-md text-xs font-bold font-mono uppercase tracking-wider transition-all duration-200 ${
                activeBrand === b.id
                  ? 'bg-[var(--c-active-dark)] text-[var(--c-text-on-dark)] shadow-sm'
                  : 'text-muted hover:text-[var(--c-text-primary)]'
              }`}
            >
              {b.label}
            </button>
          ))}
        </div>
      </div>

      <div className="main-grid">
        {/* Left Column: Post Generator */}
        <div className="space-y-6">
          <div className="card space-y-4">
            <h3 className="card-title text-[var(--c-gold-dark)] flex items-center gap-1.5 uppercase font-mono tracking-wider text-xs">
              <Camera className="w-4 h-4" /> Brand Copywriter
            </h3>
            
            <div className="space-y-3 font-mono text-xs">
              <div className="form-group">
                <label className="form-label mb-1 block uppercase">Visual Asset Prompt (Stable Diffusion)</label>
                <textarea
                  value={newPrompt}
                  onChange={e => setNewPrompt(e.target.value)}
                  placeholder="e.g. Close-up photo of amber glass jar container on marble table..."
                  className="form-textarea w-full h-24 text-[11px] font-mono"
                />
              </div>

              <div className="flex gap-2">
                <button className="btn btn-primary flex-1 flex items-center justify-center gap-1.5">
                  <Image className="w-4 h-4" /> Generate Image
                </button>
                <button className="btn btn-secondary flex-1 flex items-center justify-center gap-1.5">
                  <MessageSquare className="w-4 h-4" /> Generate Copy
                </button>
              </div>
            </div>
          </div>
        </div>

        {/* Right Column: Draft Queue */}
        <div className="space-y-4">
          <h3 className="section-label uppercase font-mono tracking-wider text-xs block text-muted mb-2">Content Pipeline Drafts</h3>

          {drafts.length === 0 ? (
            <p className="empty-state py-12">No draft posts queued. Ask Hermes to write content.</p>
          ) : (
            drafts.map(post => (
              <div key={post.id} className="card p-5 space-y-3 text-xs font-mono">
                <div className="flex items-center justify-between border-b border-[var(--c-card-border)] pb-2 mb-2">
                  <span className="badge badge-locked font-bold">{post.id}</span>
                  <div className="flex items-center gap-1.5">
                    <span className={`badge ${post.status === 'APPROVED' ? 'badge-completed' : 'badge-pending'}`}>
                      {post.status}
                    </span>
                    <span className="text-[10px] text-muted flex items-center gap-1">
                      <Clock className="w-3 h-3" /> {post.scheduledTime}
                    </span>
                  </div>
                </div>

                <p className="text-[12px] text-primary leading-relaxed bg-[var(--c-input-bg)] p-3 rounded-lg border border-[var(--c-card-border)] whitespace-pre-wrap">
                  {post.caption}
                </p>

                <div className="text-[11px] text-muted space-y-1.5">
                  <span className="font-bold text-[var(--c-gold-dark)] block">IMAGE PROMPT:</span>
                  <p className="italic">{post.imagePrompt}</p>
                </div>

                <div className="flex justify-end gap-2 pt-2 border-t border-[var(--c-card-border)]">
                  {post.status === 'DRAFT' && (
                    <button className="btn btn-secondary btn-sm flex items-center gap-1">
                      Approve Copy
                    </button>
                  )}
                  <button className="btn btn-primary btn-sm flex items-center gap-1">
                    <Play className="w-3 h-3" /> Post Now
                  </button>
                </div>
              </div>
            ))
          )}
        </div>
      </div>
    </div>
  );
}
