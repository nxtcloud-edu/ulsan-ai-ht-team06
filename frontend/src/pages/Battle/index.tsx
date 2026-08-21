import { useState, useEffect, useRef, useCallback } from "react";
import { useNavigate } from "react-router-dom";
import { api, ApiError } from "../../lib/api";
import { Reservation, BattlesMe, BattleCandidate, Battle } from "../../lib/types";
import { getUser } from "../../stores/auth";
import { Button, Card, Badge, EmptyState } from "../../components";

const ERROR_MESSAGES: Record<string, string> = {
  battle_unavailable: "상대방이 현재 배틀을 진행할 수 없습니다.",
  battle_forbidden: "배틀 권한이 없습니다.",
  battle_not_pending: "이미 처리된 배틀입니다.",
};

function getSeoulHour(): number {
  const now = new Date();
  const seoulTime = new Date(now.toLocaleString("en-US", { timeZone: "Asia/Seoul" }));
  return seoulTime.getHours();
}

function getSeoulDateStr(): string {
  const now = new Date();
  const seoulTime = new Date(now.toLocaleString("en-US", { timeZone: "Asia/Seoul" }));
  const y = seoulTime.getFullYear();
  const m = String(seoulTime.getMonth() + 1).padStart(2, "0");
  const d = String(seoulTime.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

export default function BattlePage() {
  const navigate = useNavigate();
  const user = getUser();
  const [reservations, setReservations] = useState<Reservation[]>([]);
  const [selectedRes, setSelectedRes] = useState<number | null>(null);
  const [candidates, setCandidates] = useState<BattleCandidate[]>([]);
  const [battleState, setBattleState] = useState<BattlesMe>({ incoming: [], outgoing: [], active: [] });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [challengingId, setChallengingId] = useState<number | null>(null);
  const pollRef = useRef<ReturnType<typeof setInterval> | null>(null);

  const fetchReservations = useCallback(async () => {
    try {
      const all = await api.get<Reservation[]>("/api/reservations/me");
      const todayStr = getSeoulDateStr();
      const currentHour = getSeoulHour();
      const active = all.filter(
        (r) =>
          r.status === "booked" &&
          r.res_date === todayStr &&
          r.start_hour <= currentHour &&
          r.end_hour > currentHour
      );
      setReservations(active);
      if (active.length === 1 && !selectedRes) {
        setSelectedRes(active[0].id);
      }
    } catch {
      // ignore
    } finally {
      setLoading(false);
    }
  }, [selectedRes]);

  const fetchCandidates = useCallback(async () => {
    if (!selectedRes) {
      setCandidates([]);
      return;
    }
    try {
      const data = await api.get<BattleCandidate[]>(
        `/api/battles/open?challenger_res_id=${selectedRes}`
      );
      setCandidates(data);
    } catch {
      setCandidates([]);
    }
  }, [selectedRes]);

  const fetchBattles = useCallback(async () => {
    try {
      const data = await api.get<BattlesMe>("/api/battles/me");
      setBattleState(data);
      if (data.active.length > 0) {
        const myId = user?.id;
        for (const b of data.active) {
          if (b.challenger.user_id === myId || b.opponent.user_id === myId) {
            navigate(`/battle/${b.id}`);
            return;
          }
        }
      }
    } catch {
      // ignore
    }
  }, [user, navigate]);

  useEffect(() => {
    fetchReservations();
  }, [fetchReservations]);

  useEffect(() => {
    fetchCandidates();
  }, [fetchCandidates]);

  useEffect(() => {
    fetchBattles();
    pollRef.current = setInterval(fetchBattles, 3000);
    return () => {
      if (pollRef.current) clearInterval(pollRef.current);
    };
  }, [fetchBattles]);

  const handleChallenge = async (opponentResId: number) => {
    if (!selectedRes) return;
    setChallengingId(opponentResId);
    setError(null);
    try {
      await api.post<Battle>("/api/battles", {
        challenger_res_id: selectedRes,
        opponent_res_id: opponentResId,
      });
      await fetchBattles();
      await fetchCandidates();
    } catch (e) {
      if (e instanceof ApiError) {
        setError(ERROR_MESSAGES[e.detail] || e.detail);
      }
    } finally {
      setChallengingId(null);
    }
  };

  const handleAccept = async (battleId: number) => {
    setError(null);
    try {
      await api.post<Battle>(`/api/battles/${battleId}/accept`);
      navigate(`/battle/${battleId}`);
    } catch (e) {
      if (e instanceof ApiError) {
        setError(ERROR_MESSAGES[e.detail] || e.detail);
      }
    }
  };

  if (loading) {
    return <div style={{ padding: "20px", textAlign: "center", color: "#888" }}>로딩 중...</div>;
  }

  if (reservations.length === 0) {
    return (
      <div style={{ padding: "20px" }}>
        <EmptyState
          icon="🎤"
          title="활성 예약이 없습니다"
          description="현재 시간에 진행 중인 예약이 있어야 배틀에 참가할 수 있습니다."
        />
      </div>
    );
  }

  return (
    <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "16px" }}>
      <h2 style={{ fontSize: "18px", fontWeight: 700, margin: 0 }}>⚔️ 배틀</h2>

      {error && (
        <div style={{ background: "#FFF3F3", color: "#D32F2F", padding: "12px", borderRadius: "12px", fontSize: "13px" }}>
          {error}
        </div>
      )}

      {/* Reservation selector */}
      <div>
        <div style={{ fontSize: "13px", color: "#666", marginBottom: "8px" }}>내 활성 예약 선택</div>
        <div style={{ display: "flex", gap: "8px", flexWrap: "wrap" }}>
          {reservations.map((r) => (
            <Button
              key={r.id}
              variant={selectedRes === r.id ? "primary" : "secondary"}
              size="sm"
              onClick={() => setSelectedRes(r.id)}
            >
              {r.room.name} ({r.start_hour}:00-{r.end_hour}:00)
            </Button>
          ))}
        </div>
      </div>

      {/* Incoming battles */}
      {battleState.incoming.length > 0 && (
        <div>
          <div style={{ fontSize: "14px", fontWeight: 600, marginBottom: "8px" }}>📩 받은 도전</div>
          {battleState.incoming.map((b) => (
            <Card key={b.id} style={{ marginBottom: "8px" }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <div>
                  <div style={{ fontWeight: 600, fontSize: "14px" }}>{b.challenger.nickname}</div>
                  <div style={{ fontSize: "12px", color: "#666" }}>{b.challenger.room_name}</div>
                </div>
                <Button size="sm" onClick={() => handleAccept(b.id)}>
                  수락
                </Button>
              </div>
            </Card>
          ))}
        </div>
      )}

      {/* Outgoing battles */}
      {battleState.outgoing.length > 0 && (
        <div>
          <div style={{ fontSize: "14px", fontWeight: 600, marginBottom: "8px" }}>📤 보낸 도전</div>
          {battleState.outgoing.map((b) => (
            <Card key={b.id} style={{ marginBottom: "8px" }}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <div>
                  <div style={{ fontWeight: 600, fontSize: "14px" }}>{b.opponent.nickname}</div>
                  <div style={{ fontSize: "12px", color: "#666" }}>{b.opponent.room_name}</div>
                </div>
                <Badge color="#666" bg="#F0F0F0">대기 중</Badge>
              </div>
            </Card>
          ))}
        </div>
      )}

      {/* Active battles */}
      {battleState.active.length > 0 && (
        <div>
          <div style={{ fontSize: "14px", fontWeight: 600, marginBottom: "8px" }}>🔥 진행 중</div>
          {battleState.active.map((b) => (
            <Card key={b.id} style={{ marginBottom: "8px", cursor: "pointer" }} onClick={() => navigate(`/battle/${b.id}`)}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                <div>
                  <span style={{ fontWeight: 600 }}>{b.challenger.nickname}</span>
                  <span style={{ color: "#888", margin: "0 6px" }}>vs</span>
                  <span style={{ fontWeight: 600 }}>{b.opponent.nickname}</span>
                </div>
                <Badge>진행 중</Badge>
              </div>
            </Card>
          ))}
        </div>
      )}

      {/* Candidates */}
      {selectedRes && (
        <div>
          <div style={{ fontSize: "14px", fontWeight: 600, marginBottom: "8px" }}>🎯 도전 가능한 상대</div>
          {candidates.length === 0 ? (
            <EmptyState
              icon="🔍"
              title="도전 가능한 상대가 없습니다"
              description="같은 매장에서 현재 활성 예약 중인 다른 고객이 없습니다."
            />
          ) : (
            candidates.map((c) => (
              <Card key={c.opponent_res_id} style={{ marginBottom: "8px" }}>
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                  <div>
                    <div style={{ fontWeight: 600, fontSize: "14px" }}>{c.nickname}</div>
                    <div style={{ fontSize: "12px", color: "#666" }}>
                      {c.room_name} · {c.start_hour}:00-{c.end_hour}:00
                    </div>
                  </div>
                  <Button
                    size="sm"
                    onClick={() => handleChallenge(c.opponent_res_id)}
                    disabled={challengingId === c.opponent_res_id}
                  >
                    {challengingId === c.opponent_res_id ? "..." : "도전"}
                  </Button>
                </div>
              </Card>
            ))
          )}
        </div>
      )}
    </div>
  );
}
