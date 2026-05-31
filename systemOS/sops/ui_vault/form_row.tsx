// form_row.tsx — Label + input/select/textarea field with optional error state.
// Composes into forms and settings pages.

import React from 'react';

type FieldType = 'input' | 'select' | 'textarea';

interface SelectOption { value: string; label: string; }

interface FormRowProps {
  label: string;
  type?: FieldType;
  value: string;
  onChange: (val: string) => void;
  placeholder?: string;
  error?: string;
  hint?: string;
  options?: SelectOption[]; // for type='select'
  rows?: number;            // for type='textarea'
  disabled?: boolean;
  required?: boolean;
}

const baseStyle: React.CSSProperties = {
  width: '100%',
  background: 'var(--c-input-bg)',
  border: '1px solid var(--c-card-border)',
  borderRadius: 6,
  color: 'var(--c-text-primary)',
  fontSize: 13,
  fontFamily: 'inherit',
  outline: 'none',
  transition: 'border-color 0.15s',
};

export function FormRow({
  label, type = 'input', value, onChange, placeholder, error, hint,
  options = [], rows = 4, disabled = false, required = false,
}: FormRowProps) {
  const borderColor = error ? 'var(--c-error)' : 'var(--c-card-border)';

  const handleFocus = (e: React.FocusEvent<HTMLElement>) => {
    (e.target as HTMLElement).style.borderColor = error ? 'var(--c-error)' : 'var(--c-gold)';
  };
  const handleBlur = (e: React.FocusEvent<HTMLElement>) => {
    (e.target as HTMLElement).style.borderColor = borderColor;
  };

  return (
    <div style={{ marginBottom: 16 }}>
      <label style={{
        display: 'block', fontSize: 11, fontWeight: 600,
        color: 'var(--c-text-muted)', textTransform: 'uppercase',
        letterSpacing: '0.7px', marginBottom: 5,
      }}>
        {label}{required && <span style={{ color: 'var(--c-error)', marginLeft: 3 }}>*</span>}
      </label>

      {type === 'select' ? (
        <select
          value={value}
          onChange={e => onChange(e.target.value)}
          disabled={disabled}
          style={{ ...baseStyle, height: 36, padding: '0 10px', borderColor }}
          onFocus={handleFocus} onBlur={handleBlur}
        >
          {options.map(o => <option key={o.value} value={o.value}>{o.label}</option>)}
        </select>
      ) : type === 'textarea' ? (
        <textarea
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
          disabled={disabled}
          rows={rows}
          style={{ ...baseStyle, padding: '8px 10px', resize: 'vertical', borderColor }}
          onFocus={handleFocus} onBlur={handleBlur}
        />
      ) : (
        <input
          type="text"
          value={value}
          onChange={e => onChange(e.target.value)}
          placeholder={placeholder}
          disabled={disabled}
          style={{ ...baseStyle, height: 36, padding: '0 10px', borderColor }}
          onFocus={handleFocus} onBlur={handleBlur}
        />
      )}

      {error && (
        <p style={{ fontSize: 11, color: 'var(--c-error)', marginTop: 4 }}>{error}</p>
      )}
      {hint && !error && (
        <p style={{ fontSize: 11, color: 'var(--c-text-muted)', marginTop: 4 }}>{hint}</p>
      )}
    </div>
  );
}
