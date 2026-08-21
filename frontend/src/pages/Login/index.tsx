import React, { useState } from "react";
import { useNavigate } from "react-router-dom";
import { api, ApiError } from "../../lib/api";
import { setAuth } from "../../stores/auth";
import { LoginResponse } from "../../lib/types";
import { Button } from "../../components/Button";

const DEMO_ACCOUNTS = [
  { username: "customer1", label: "민수 (고객1)" },
  { username: "customer2", label: "지윤 (고객2)" },
  { username: "customer3", label: "서준 (고객3)" },
  { username: "owner1", label: "사장님 (업주)" },
];

export default function LoginPage() {
  const navigate = useNavigate();
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [loading, setLoading] = useState(false);

  const doLogin = async (u: string, p: string) => {
    setLoading(true);
    setError("");
    try {
      const res = await api.post<LoginResponse>("/api/auth/login", {
        username: u,
        password: p,
      });
      setAuth({ token: res.token, user: res.user });
      navigate(res.user.role === "owner" ? "/owner" : "/");
    } catch (e) {
      if (e instanceof ApiError) {
        setError(e.detail === "invalid_credentials" ? "아이디 또는 비밀번호가 올바르지 않습니다." : e.detail);
      } else {
        setError("서버 연결에 실패했습니다.");
      }
    } finally {
      setLoading(false);
    }
  };

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault();
    if (!username || !password) return;
    doLogin(username, password);
  };

  return (
    <div
      style={{
        width: "100%",
        maxWidth: "420px",
        margin: "0 auto",
        minHeight: "100dvh",
        display: "flex",
        flexDirection: "column",
        justifyContent: "center",
        padding: "32px 20px",
        background: "#FAFAFA",
      }}
    >
      <div style={{ textAlign: "center", marginBottom: "32px" }}>
        <div style={{ fontSize: "48px", marginBottom: "8px" }}>🎤</div>
        <h1 style={{ fontSize: "24px", fontWeight: 700, color: "#191600", margin: "0 0 8px" }}>
          모두의 노래방
        </h1>
        <p style={{ fontSize: "13px", color: "#888", margin: 0 }}>
          울산 노래방 예약 데모
        </p>
      </div>

      <form onSubmit={handleSubmit} style={{ marginBottom: "24px" }}>
        <input
          type="text"
          placeholder="아이디"
          value={username}
          onChange={(e) => setUsername(e.target.value)}
          style={{
            width: "100%",
            padding: "14px 16px",
            border: "1px solid #ddd",
            borderRadius: "12px",
            fontSize: "15px",
            marginBottom: "12px",
            boxSizing: "border-box",
            fontFamily: "inherit",
          }}
        />
        <input
          type="password"
          placeholder="비밀번호"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          style={{
            width: "100%",
            padding: "14px 16px",
            border: "1px solid #ddd",
            borderRadius: "12px",
            fontSize: "15px",
            marginBottom: "16px",
            boxSizing: "border-box",
            fontFamily: "inherit",
          }}
        />
        {error && (
          <p style={{ color: "#e53e3e", fontSize: "13px", margin: "0 0 12px" }}>{error}</p>
        )}
        <Button type="submit" fullWidth disabled={loading}>
          {loading ? "로그인 중..." : "로그인"}
        </Button>
      </form>

      <div>
        <p style={{ fontSize: "13px", color: "#888", textAlign: "center", marginBottom: "12px" }}>
          데모 계정으로 빠른 로그인
        </p>
        <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "8px" }}>
          {DEMO_ACCOUNTS.map((acc) => (
            <Button
              key={acc.username}
              variant="secondary"
              size="sm"
              onClick={() => doLogin(acc.username, "demo1234")}
              disabled={loading}
            >
              {acc.label}
            </Button>
          ))}
        </div>
      </div>

      <p
        style={{
          fontSize: "11px",
          color: "#aaa",
          textAlign: "center",
          marginTop: "32px",
          lineHeight: 1.5,
        }}
      >
        ⚠️ 본 서비스는 해커톤 데모입니다.<br />
        예약은 실제 매장에 전송되지 않습니다.
      </p>
    </div>
  );
}
