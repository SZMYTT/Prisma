import React from 'react';
import type { CategorySetting } from '../types';
import CategoryRow from '../components/CategoryRow';

interface CategoriesTabProps {
  categories: CategorySetting[];
  onSave: (category: string, systemPrompt: string, affinityHardware: string, maxRetries: number) => void;
}

export default function CategoriesTab({ categories, onSave }: CategoriesTabProps) {
  return (
    <div className="space-y-6">
      <div className="page-header">
        <div>
          <h2 className="page-title">Category Settings</h2>
          <p className="page-subtitle">Configure system prompts, hardware affinity, and retry limits per category.</p>
        </div>
      </div>

      <div className="card text-left space-y-6">
        <div className="grid grid-cols-1 gap-6">
          {categories.length > 0
            ? categories.map(cat => <CategoryRow key={cat.category} cat={cat} onSave={onSave} />)
            : <div className="empty-state py-12">No categories found.</div>}
        </div>
      </div>
    </div>
  );
}
