import { useState, useEffect, useRef, useCallback } from "react";
import { useParams, useNavigate } from "react-router-dom";
import { api, ApiError } from "../../lib/api";
import { Battle } from "../../lib/types";
import { getUser } from "../../stores/auth";
import { Button, Card, Badge } from "../../components";

const ERROR_MESSAGES: Record<string, string> = {
  score_already_submitted: "이미 점수를 제출했습니다.",
  battle_forbidden: "배틀 권한이 없습니다.",
};

export default function BattleDetailPage() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const user = getUser();
  const [battle, setBattle] = useState<Battle | null>(null);
  const [songNumber, setSongNumber] = useState("");
  const [score, setScore] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [submitting, setSubmitting] = useState(false);
  const [submitted, setSubmitted] = useState(false);
  const pollRef = useRef<ReturnType<typeof setInterval> | null>(null);

  const clearPoll = useCallback(() => {
    if (pollRef.current) {
      clearInterval(pollRef.current);
      pollRef.current = null;
    }
  }, []);

  const fetchBattle = useCallback(async () => {
    if (!id) return;
    try {
      const data = await api.get<Battle>(`/api/battles/${id}`);
      setBattle(data);
      if (data.status === "finished") {
        clearPoll();
      }
    } catch (e) {
      if (e instanceof ApiError && e.status === 403) {
        navigate("/battle");
      }
    }
  }, [id, clearPoll, navigate]);

  useEffect(() => {
    fetchBattle();
    pollRef.current = setInterval(fetchBattle, 3000);
    return () => {
      clearPoll();
    };
  }, [fetchBattle, clearPoll]);

  const getMyResId = (): number | null => {
    if (!battle || !user) return null;
    if (battle.challenger.user_id === user.id) return battle.challenger.reservation_id;
    if (battle.opponent.user_id === user.id) return battle.opponent.reservation_id;
    return null;
  };

  const hasMyScore = (): boolean => {
    if (!battle || !user) return false;
    if (battle.challenger.user_id === user.id) return battle.challenger.score !== null;
    if (battle.opponent.user_id === user.id) return battle.opponent.score !== null;
    return false;
  };

  const handleSubmitScore = async (e: React.FormEvent) => {
    e.preventDefault();
    const resId = getMyResId();
    if (!resId || !id) return;

    const scoreNum = parseInt(score, 10);
    if (isNaN(scoreNum) || scoreNum < 0 || scoreNum > 100) {
      setError("점수는 0~100 사이의 숫자를 입력하세요.");
      return;
    }
    if (!songNumber.trim()) {
      setError("곡 번호를 입력하세요.");
      return;
    }

    setSubmitting(true);
    setError(null);
    try {
      const data = await api.post<Battle>(`/api/battles/${id}/score`, {
        res_id: resId,
        song_number: songNumber.trim(),
        score: scoreNum,
      });
      setBattle(data);
      setSubmitted(true);
      if (data.status === "finished") {
        clearPoll();
      }
    } catch (e) {
      if (e instanceof ApiError) {
        if (e.status === 409) {
          setError(ERROR_MESSAGES.score_already_submitted);
          setSubmitted(true);
        } else if (e.status === 404) {
          setError("존재하지 않는 곡 번호입니다.");
        } else if (e.status === 403) {
          setError(ERROR_MESSAGES.battle_forbidden);
        } else {
          setError(e.detail);
        }
      }
    } finally {
      setSubmitting(false);
    }
  };

  const getResultBanner = () => {
    if (!battle || battle.status !== "finished" || !user) return null;

    if (battle.is_tie) {
      return (
        <div style={{ background: "#FFF9C4", borderRadius: "16px", padding: "20px", textAlign: "center" }}>
          <div style={{ fontSize: "32px", marginBottom: "8px" }}>🤝</div>
          <div style={{ fontSize: "18px", fontWeight: 700 }}>무승부!</div>
        </div>
      );
    }

    const myResId = getMyResId();
    const isWinner = battle.winner_res_id === myResId;

    return (
      <div style={{ background: isWinner ? "#E8F5E9" : "#FFEBEE", borderRadius: "16px", padding: "20px", textAlign: "center" }}>
        <div style={{ fontSize: "32px", marginBottom: "8px" }}>{isWinner ? "🏆" : "😢"}</div>
        <div style={{ fontSize: "18px", fontWeight: 700 }}>
          {isWinner ? "승리!" : "패배"}
        </div>
      </div>
    );
  };

  if (!battle) {
    return <div style={{ padding: "20px", textAlign: "center", color: "#888" }}>로딩 중...</div>;
  }

  return (
    <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "16px" }}>
      <div style={{ display: "flex", alignItems: "center", gap: "8px" }}>
        <button
          onClick={() => navigate("/battle")}
          style={{ background: "none", border: "none", fontSize: "18px", cursor: "pointer", padding: "4px" }}
          aria-label="뒤로 가기"
        >
          ←
        </button>
        <h2 style={{ fontSize: "18px", fontWeight: 700, margin: 0 }}>⚔️ 배틀 스코어보드</h2>
        <Badge color={battle.status === "finished" ? "#fff" : "#191600"} bg={battle.status === "finished" ? "#4CAF50" : "#FEE500"}>
          {battle.status === "accepted" ? "진행 중" : "종료"}
        </Badge>
      </div>

      {/* Result banner */}
      {getResultBanner()}

      {/* Scoreboard */}
      <div style={{ display: "flex", gap: "12px" }}>
        <Card style={{ flex: 1, textAlign: "center" }}>
          <div style={{ fontSize: "12px", color: "#888", marginBottom: "4px" }}>도전자</div>
          <div style={{ fontWeight: 700, fontSize: "15px", marginBottom: "4px" }}>{battle.challenger.nickname}</div>
          <div style={{ fontSize: "12px", color: "#666", marginBottom: "8px" }}>{battle.challenger.room_name}</div>
          <div style={{ fontSize: "28px", fontWeight: 700, color: battle.challenger.score !== null ? "#191600" : "#CCC" }}>
            {battle.challenger.score !== null ? battle.challenger.score : "—"}
          </div>
        </Card>
        <div style={{ display: "flex", alignItems: "center", fontWeight: 700, fontSize: "20px", color: "#888" }}>
          VS
        </div>
        <Card style={{ flex: 1, textAlign: "center" }}>
          <div style={{ fontSize: "12px", color: "#888", marginBottom: "4px" }}>상대</div>
          <div style={{ fontWeight: 700, fontSize: "15px", marginBottom: "4px" }}>{battle.opponent.nickname}</div>
          <div style={{ fontSize: "12px", color: "#666", marginBottom: "8px" }}>{battle.opponent.room_name}</div>
          <div style={{ fontSize: "28px", fontWeight: 700, color: battle.opponent.score !== null ? "#191600" : "#CCC" }}>
            {battle.opponent.score !== null ? battle.opponent.score : "—"}
          </div>
        </Card>
      </div>

      {/* Score submission */}
      {battle.status === "accepted" && !hasMyScore() && !submitted && (
        <Card>
          <form onSubmit={handleSubmitScore}>
            <label style={{ display: "block", fontSize: "14px", fontWeight: 600, marginBottom: "12px" }}>
              노래방 기기 점수를 입력하세요
            </label>
            <div style={{ display: "flex", flexDirection: "column", gap: "10px" }}>
              <input
                type="text"
                placeholder="곡 번호 (예: 49217)"
                value={songNumber}
                onChange={(e) => setSongNumber(e.target.value)}
                style={{
                  padding: "12px",
                  borderRadius: "12px",
                  border: "1px solid #E0E0E0",
                  fontSize: "14px",
                  outline: "none",
                }}
              />
              <input
                type="number"
                placeholder="점수 (0-100)"
                min={0}
                max={100}
                value={score}
                onChange={(e) => setScore(e.target.value)}
                style={{
                  padding: "12px",
                  borderRadius: "12px",
                  border: "1px solid #E0E0E0",
                  fontSize: "14px",
                  outline: "none",
                }}
              />
              <Button type="submit" fullWidth disabled={submitting}>
                {submitting ? "제출 중..." : "점수 제출"}
              </Button>
            </div>
          </form>
        </Card>
      )}

      {/* Already submitted indicator */}
      {(hasMyScore() || submitted) && battle.status === "accepted" && (
        <Card>
          <div style={{ textAlign: "center", color: "#4CAF50", fontWeight: 600, fontSize: "14px" }}>
            ✅ 점수가 제출되었습니다. 상대방의 점수를 기다리는 중...
          </div>
        </Card>
      )}

      {error && (
        <div style={{ background: "#FFF3F3", color: "#D32F2F", padding: "12px", borderRadius: "12px", fontSize: "13px" }}>
          {error}
        </div>
      )}
    </div>
  );
}
