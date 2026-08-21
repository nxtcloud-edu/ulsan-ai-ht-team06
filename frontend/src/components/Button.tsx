import React from "react";

interface ButtonProps extends React.ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: "primary" | "secondary" | "ghost";
  size?: "sm" | "md" | "lg";
  fullWidth?: boolean;
}

export function Button({
  variant = "primary",
  size = "md",
  fullWidth = false,
  children,
  style,
  ...props
}: ButtonProps) {
  const base: React.CSSProperties = {
    border: "none",
    borderRadius: "12px",
    fontWeight: 600,
    cursor: props.disabled ? "not-allowed" : "pointer",
    opacity: props.disabled ? 0.5 : 1,
    width: fullWidth ? "100%" : undefined,
    fontFamily: "inherit",
    transition: "background 0.15s",
  };

  const variants: Record<string, React.CSSProperties> = {
    primary: { background: "#FEE500", color: "#191600" },
    secondary: { background: "#F5F5F5", color: "#191600" },
    ghost: { background: "transparent", color: "#191600" },
  };

  const sizes: Record<string, React.CSSProperties> = {
    sm: { padding: "8px 12px", fontSize: "13px" },
    md: { padding: "12px 20px", fontSize: "15px" },
    lg: { padding: "16px 24px", fontSize: "16px" },
  };

  return (
    <button
      style={{ ...base, ...variants[variant], ...sizes[size], ...style }}
      {...props}
    >
      {children}
    </button>
  );
}
