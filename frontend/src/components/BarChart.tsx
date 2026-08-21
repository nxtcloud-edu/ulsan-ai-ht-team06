import React from "react";

interface BarChartProps {
  data: { label: string; value: number }[];
  maxHeight?: number;
  barColor?: string;
  label?: string;
}

export function BarChart({
  data,
  maxHeight = 120,
  barColor = "#FEE500",
  label,
}: BarChartProps) {
  const maxVal = Math.max(...data.map((d) => d.value), 1);
  return (
    <div>
      {label && (
        <div style={{ fontSize: "13px", fontWeight: 600, marginBottom: "8px", color: "#191600" }}>
          {label}
        </div>
      )}
      <div
        style={{
          display: "flex",
          alignItems: "flex-end",
          gap: "2px",
          height: `${maxHeight}px`,
          overflow: "hidden",
        }}
      >
        {data.map((d, i) => (
          <div
            key={i}
            style={{
              flex: "1 1 0",
              display: "flex",
              flexDirection: "column",
              alignItems: "center",
              justifyContent: "flex-end",
              height: "100%",
            }}
          >
            <div
              style={{
                width: "100%",
                maxWidth: "20px",
                height: `${(d.value / maxVal) * maxHeight}px`,
                background: barColor,
                borderRadius: "4px 4px 0 0",
                minHeight: d.value > 0 ? "2px" : "0",
              }}
            />
            <div
              style={{
                fontSize: "9px",
                color: "#888",
                marginTop: "4px",
                whiteSpace: "nowrap",
              }}
            >
              {d.label}
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
