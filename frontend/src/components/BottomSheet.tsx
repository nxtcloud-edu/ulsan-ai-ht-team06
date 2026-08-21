import React from "react";

interface BottomSheetProps {
  open: boolean;
  onClose: () => void;
  children: React.ReactNode;
  title?: string;
}

export function BottomSheet({ open, onClose, children, title }: BottomSheetProps) {
  if (!open) return null;
  return (
    <div
      style={{
        position: "fixed",
        inset: 0,
        zIndex: 1000,
        display: "flex",
        alignItems: "flex-end",
        justifyContent: "center",
      }}
    >
      <div
        onClick={onClose}
        style={{
          position: "absolute",
          inset: 0,
          background: "rgba(0,0,0,0.4)",
        }}
      />
      <div
        style={{
          position: "relative",
          width: "100%",
          maxWidth: "420px",
          background: "#fff",
          borderRadius: "16px 16px 0 0",
          padding: "24px 20px",
          maxHeight: "70vh",
          overflowY: "auto",
        }}
      >
        {title && (
          <h3 style={{ margin: "0 0 16px", fontSize: "18px", fontWeight: 700 }}>
            {title}
          </h3>
        )}
        {children}
      </div>
    </div>
  );
}
