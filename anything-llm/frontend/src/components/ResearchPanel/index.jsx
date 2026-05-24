/**
 * ResearchPanel — slides in from the right when agent outputs a structured report
 * Triggered by: messages containing a ```research code block
 */
import { useState, useEffect } from "react";

const PANEL_TRIGGER = "```research";

export default function ResearchPanel({ messages }) {
  const [report, setReport] = useState(null);
  const [visible, setVisible] = useState(false);

  useEffect(() => {
    // Find the latest message containing a research block
    const latest = [...messages].reverse().find(
      (m) => m.role === "assistant" && m.content?.includes(PANEL_TRIGGER)
    );

    if (latest) {
      const match = latest.content.match(/```research\n([\s\S]*?)```/);
      if (match) {
        setReport(parseResearchBlock(match[1]));
        setVisible(true);
      }
    }
  }, [messages]);

  function parseResearchBlock(raw) {
    // Parses key: value pairs and ## sections from the research block
    const lines = raw.split("\n");
    const sections = [];
    let current = { title: "Overview", items: [] };

    lines.forEach((line) => {
      if (line.startsWith("## ")) {
        sections.push(current);
        current = { title: line.replace("## ", ""), items: [] };
      } else if (line.startsWith("- ")) {
        current.items.push({ type: "bullet", text: line.replace("- ", "") });
      } else if (line.includes(":")) {
        const [key, ...rest] = line.split(":");
        current.items.push({ type: "field", key: key.trim(), value: rest.join(":").trim() });
      } else if (line.trim()) {
        current.items.push({ type: "text", text: line });
      }
    });
    sections.push(current);
    return sections.filter((s) => s.items.length > 0);
  }

  if (!visible || !report) return null;

  return (
    <div
      style={{
        width: "380px",
        minWidth: "380px",
        borderLeft: "0.5px solid var(--theme-sidebar-border)",
        background: "var(--theme-bg-secondary)",
        display: "flex",
        flexDirection: "column",
        overflow: "hidden",
      }}
    >
      {/* Header */}
      <div
        style={{
          padding: "14px 16px",
          borderBottom: "0.5px solid var(--theme-sidebar-border)",
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
        }}
      >
        <span style={{ fontSize: 13, fontWeight: 500 }}>Research output</span>
        <button
          onClick={() => setVisible(false)}
          style={{ background: "none", border: "none", cursor: "pointer", fontSize: 18, color: "var(--theme-text-secondary)" }}
        >
          ×
        </button>
      </div>

      {/* Content */}
      <div style={{ flex: 1, overflowY: "auto", padding: "16px" }}>
        {report.map((section, i) => (
          <div key={i} style={{ marginBottom: 20 }}>
            <div
              style={{
                fontSize: 11,
                fontWeight: 500,
                textTransform: "uppercase",
                letterSpacing: "0.08em",
                color: "var(--theme-text-secondary)",
                marginBottom: 8,
              }}
            >
              {section.title}
            </div>
            {section.items.map((item, j) => {
              if (item.type === "field") {
                return (
                  <div
                    key={j}
                    style={{
                      display: "flex",
                      justifyContent: "space-between",
                      fontSize: 13,
                      padding: "5px 0",
                      borderBottom: "0.5px solid var(--theme-sidebar-border)",
                    }}
                  >
                    <span style={{ color: "var(--theme-text-secondary)" }}>{item.key}</span>
                    <span style={{ fontWeight: 500 }}>{item.value}</span>
                  </div>
                );
              }
              if (item.type === "bullet") {
                return (
                  <div key={j} style={{ fontSize: 13, padding: "3px 0", paddingLeft: 12, color: "var(--theme-text-primary)" }}>
                    · {item.text}
                  </div>
                );
              }
              return (
                <div key={j} style={{ fontSize: 13, padding: "3px 0", color: "var(--theme-text-secondary)" }}>
                  {item.text}
                </div>
              );
            })}
          </div>
        ))}
      </div>

      {/* Footer actions */}
      <div
        style={{
          padding: "12px 16px",
          borderTop: "0.5px solid var(--theme-sidebar-border)",
          display: "flex",
          gap: 8,
        }}
      >
        <button
          onClick={() => {
            const text = report.map(s => `## ${s.title}\n${s.items.map(i => i.key ? `${i.key}: ${i.value}` : i.text).join("\n")}`).join("\n\n");
            navigator.clipboard.writeText(text);
          }}
          style={{ fontSize: 12, padding: "5px 12px", cursor: "pointer" }}
        >
          Copy
        </button>
        <button
          onClick={() => setVisible(false)}
          style={{ fontSize: 12, padding: "5px 12px", cursor: "pointer" }}
        >
          Close
        </button>
      </div>
    </div>
  );
}
