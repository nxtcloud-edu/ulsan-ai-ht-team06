import React from "react";

interface EmptyStateProps {
  icon?: string;
  title: string;
  description?: string;
}

export function EmptyState({ icon = "📭", title, description }: EmptyStateProps) {
  return (
    <div style={{ textAlign: "center", padding: "48px 20px" }}>
      <div style={{ fontSize: "48px", marginBottom: "12px" }}>{icon}</div>
      <h3 style={{ margin: "0 0 8px", fontSize: "16px", fontWeight: 600, color: "#191600" }}>
        {title}
      </h3>
      {description && (
        <p style={{ margin: 0, fontSize: "14px", color: "#666" }}>{description}</p>
      )}
    </div>
  );
}
