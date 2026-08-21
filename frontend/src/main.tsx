import React from "react";
import ReactDOM from "react-dom/client";
import { BrowserRouter, Routes, Route, Navigate } from "react-router-dom";
import { getUser } from "./stores/auth";
import { AppLayout } from "./layouts/AppLayout";
import LoginPage from "./pages/Login/index";
import HomePage from "./pages/Home/index";
import KaraokeDetailPage from "./pages/KaraokeDetail/index";
import MyReservationsPage from "./pages/MyReservations/index";
import BattlePage from "./pages/Battle/index";
import BattleDetailPage from "./pages/Battle/Detail";
import OwnerPage from "./pages/Owner/index";
import AssistantPage from "./pages/Assistant/index";

function RequireAuth({ role, children }: { role: "customer" | "owner"; children: React.ReactNode }) {
  const user = getUser();
  if (!user) return <Navigate to="/login" replace />;
  if (user.role !== role) {
    return <Navigate to={user.role === "owner" ? "/owner" : "/"} replace />;
  }
  return <>{children}</>;
}

function CatchAll() {
  const user = getUser();
  if (!user) return <Navigate to="/login" replace />;
  return <Navigate to={user.role === "owner" ? "/owner" : "/"} replace />;
}

function App() {
  return (
    <BrowserRouter>
      <Routes>
        <Route path="/login" element={<LoginPage />} />
        <Route element={<RequireAuth role="customer"><AppLayout /></RequireAuth>}>
          <Route path="/" element={<HomePage />} />
          <Route path="/karaoke/:id" element={<KaraokeDetailPage />} />
          <Route path="/my" element={<MyReservationsPage />} />
          <Route path="/battle" element={<BattlePage />} />
          <Route path="/battle/:id" element={<BattleDetailPage />} />
          <Route path="/assistant" element={<AssistantPage />} />
        </Route>
        <Route
          path="/owner"
          element={
            <RequireAuth role="owner">
              <AppLayout />
            </RequireAuth>
          }
        >
          <Route index element={<OwnerPage />} />
        </Route>
        <Route path="*" element={<CatchAll />} />
      </Routes>
    </BrowserRouter>
  );
}

// Global styles
const style = document.createElement("style");
style.textContent = `
  @import url(https://cdn.jsdelivr.net/gh/orioncactus/pretendard/dist/web/variable/pretendardvariable-dynamic-subset.css);

  * { box-sizing: border-box; margin: 0; padding: 0; }
  
  body {
    font-family: Pretendard Variable, Pretendard, -apple-system, BlinkMacSystemFont, system-ui, sans-serif;
    color: #191600;
    background: #FAFAFA;
    -webkit-font-smoothing: antialiased;
  }

  @keyframes shimmer {
    0% { background-position: -200% 0; }
    100% { background-position: 200% 0; }
  }
`;
document.head.appendChild(style);

ReactDOM.createRoot(document.getElementById("root")!).render(
  <React.StrictMode>
    <App />
  </React.StrictMode>
);
