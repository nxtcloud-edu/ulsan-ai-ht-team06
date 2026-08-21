import React from "react";
import { Outlet, useNavigate, useLocation } from "react-router-dom";
import { getUser } from "../stores/auth";

const tabs = [
  { path: "/", label: "홈", icon: "🏠" },
  { path: "/my", label: "예약", icon: "📋" },
  { path: "/battle", label: "배틀", icon: "⚔️" },
  { path: "/assistant", label: "AI", icon: "🤖" },
];

export function AppLayout() {
  const navigate = useNavigate();
  const location = useLocation();
  const user = getUser();
  const isOwner = user?.role === "owner";

  return (
    <div
      style={{
        width: "100%",
        maxWidth: "420px",
        margin: "0 auto",
        minHeight: "100dvh",
        display: "flex",
        flexDirection: "column",
        background: "#FAFAFA",
      }}
    >
      {/* Top bar */}
      <header
        style={{
          position: "sticky",
          top: 0,
          zIndex: 100,
          background: "#FEE500",
          padding: "14px 20px",
          display: "flex",
          alignItems: "center",
          justifyContent: "space-between",
        }}
      >
        <span style={{ fontWeight: 700, fontSize: "18px", color: "#191600" }}>
          🎤 모두의 노래방
        </span>
        <span style={{ fontSize: "13px", color: "#191600" }}>
          {user?.nickname ?? ""}
        </span>
      </header>

      {/* Content */}
      <main style={{ flex: 1, padding: "16px", overflow: "auto" }}>
        <Outlet />
      </main>

      {/* Bottom tab bar - customer only */}
      {!isOwner && (
        <nav
          style={{
            position: "sticky",
            bottom: 0,
            background: "#fff",
            borderTop: "1px solid #eee",
            display: "flex",
            padding: "8px 0",
          }}
        >
          {tabs.map((tab) => {
            const active = location.pathname === tab.path;
            return (
              <button
                key={tab.path}
                onClick={() => navigate(tab.path)}
                style={{
                  flex: 1,
                  border: "none",
                  background: "none",
                  cursor: "pointer",
                  display: "flex",
                  flexDirection: "column",
                  alignItems: "center",
                  gap: "2px",
                  padding: "4px",
                  opacity: active ? 1 : 0.5,
                  fontFamily: "inherit",
                }}
              >
                <span style={{ fontSize: "20px" }}>{tab.icon}</span>
                <span style={{ fontSize: "11px", color: "#191600", fontWeight: active ? 700 : 400 }}>
                  {tab.label}
                </span>
              </button>
            );
          })}
        </nav>
      )}
    </div>
  );
}
