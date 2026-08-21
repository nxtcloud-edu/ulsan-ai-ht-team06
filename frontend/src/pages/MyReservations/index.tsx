import { useState, useEffect } from "react";
import { api, ApiError } from "../../lib/api";
import type { Reservation } from "../../lib/types";
import { Button, Card, Badge, BottomSheet, EmptyState, Skeleton } from "../../components";

/** Get current Asia/Seoul datetime for comparison */
function getSeoulNow(): Date {
  return new Date(new Date().toLocaleString("en-US", { timeZone: "Asia/Seoul" }));
}

function isUpcoming(r: Reservation): boolean {
  if (r.status !== "booked") return false;
  const now = getSeoulNow();
  const resDate = new Date(r.res_date + "T00:00:00+09:00");
  resDate.setHours(r.start_hour, 0, 0, 0);
  return resDate > now;
}

function isPast(r: Reservation): boolean {
  if (r.status !== "booked") return false;
  const now = getSeoulNow();
  const resDate = new Date(r.res_date + "T00:00:00+09:00");
  resDate.setHours(r.start_hour, 0, 0, 0);
  return resDate <= now;
}

function isCancelled(r: Reservation): boolean {
  return r.status === "cancelled";
}

function isCancellable(r: Reservation): boolean {
  if (r.status !== "booked") return false;
  const now = getSeoulNow();
  const resDate = new Date(r.res_date + "T00:00:00+09:00");
  resDate.setHours(r.start_hour, 0, 0, 0);
  return resDate > now;
}

function formatDate(dateStr: string): string {
  const [, m, d] = dateStr.split("-");
  const days = ["일", "월", "화", "수", "목", "금", "토"];
  const dt = new Date(dateStr + "T00:00:00+09:00");
  return `${parseInt(m)}월 ${parseInt(d)}일 (${days[dt.getDay()]})`;
}

const ERROR_MESSAGES: Record<string, string> = {
  reservation_already_cancelled: "이미 취소된 예약입니다",
  reservation_already_started: "이미 시작된 예약은 취소할 수 없습니다",
  reservation_forbidden: "본인의 예약만 취소할 수 있습니다",
};

export default function MyReservationsPage() {
  const [reservations, setReservations] = useState<Reservation[]>([]);
  const [loading, setLoading] = useState(true);
  const [cancelTarget, setCancelTarget] = useState<Reservation | null>(null);
  const [cancelling, setCancelling] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [activeTab, setActiveTab] = useState<"upcoming" | "past" | "cancelled">("upcoming");

  const fetchReservations = () => {
    setLoading(true);
    api.get<Reservation[]>("/api/reservations/me")
      .then(setReservations)
      .catch(() => setError("예약 목록을 불러올 수 없습니다"))
      .finally(() => setLoading(false));
  };

  useEffect(() => {
    fetchReservations();
  }, []);

  const upcoming = reservations.filter(isUpcoming);
  const past = reservations.filter(isPast);
  const cancelled = reservations.filter(isCancelled);

  const currentList =
    activeTab === "upcoming" ? upcoming :
    activeTab === "past" ? past : cancelled;

  async function handleCancel() {
    if (!cancelTarget) return;
    setCancelling(true);
    setError(null);
    try {
      await api.delete<void>(`/api/reservations/${cancelTarget.id}`);
      setCancelTarget(null);
      fetchReservations();
    } catch (err) {
      if (err instanceof ApiError) {
        const msg = ERROR_MESSAGES[err.detail];
        setError(msg || "취소에 실패했습니다");
      } else {
        setError("취소에 실패했습니다");
      }
      setCancelTarget(null);
    } finally {
      setCancelling(false);
    }
  }

  function getStatusBadge(r: Reservation) {
    if (r.status === "cancelled") {
      return <Badge color="#C62828" bg="#FFEBEE">취소됨</Badge>;
    }
    if (isUpcoming(r)) {
      return <Badge color="#191600" bg="#FEE500">예약됨</Badge>;
    }
    return <Badge color="#555" bg="#F5F5F5">이용완료</Badge>;
  }

  if (loading) {
    return (
      <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "12px" }}>
        <Skeleton height="24px" width="40%" />
        <Skeleton height="100px" />
        <Skeleton height="100px" />
        <Skeleton height="100px" />
      </div>
    );
  }

  return (
    <div style={{ padding: "16px", display: "flex", flexDirection: "column", gap: "16px" }}>
      <h2 style={{ margin: 0, fontSize: "20px", fontWeight: 700 }}>내 예약</h2>

      {/* Tab Selector */}
      <div style={{ display: "flex", gap: "4px", background: "#F5F5F5", borderRadius: "12px", padding: "4px" }}>
        {([
          { key: "upcoming" as const, label: "예정", count: upcoming.length },
          { key: "past" as const, label: "지난 예약", count: past.length },
          { key: "cancelled" as const, label: "취소됨", count: cancelled.length },
        ]).map((tab) => (
          <button
            key={tab.key}
            onClick={() => setActiveTab(tab.key)}
            style={{
              flex: 1,
              padding: "8px 4px",
              border: "none",
              borderRadius: "8px",
              background: activeTab === tab.key ? "#fff" : "transparent",
              fontWeight: activeTab === tab.key ? 700 : 400,
              fontSize: "13px",
              cursor: "pointer",
              fontFamily: "inherit",
              boxShadow: activeTab === tab.key ? "0 1px 3px rgba(0,0,0,0.1)" : "none",
            }}
          >
            {tab.label} ({tab.count})
          </button>
        ))}
      </div>

      {/* Error Message */}
      {error && (
        <div style={{ padding: "12px", background: "#FFEBEE", borderRadius: "8px", fontSize: "14px", color: "#C62828", textAlign: "center" }}>
          {error}
        </div>
      )}

      {/* Reservation List */}
      {currentList.length === 0 ? (
        <EmptyState
          icon={activeTab === "upcoming" ? "📅" : activeTab === "past" ? "📋" : "🚫"}
          title={
            activeTab === "upcoming" ? "예정된 예약이 없습니다" :
            activeTab === "past" ? "지난 예약이 없습니다" :
            "취소된 예약이 없습니다"
          }
        />
      ) : (
        <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
          {currentList.map((r) => (
            <Card key={r.id}>
              <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", marginBottom: "8px" }}>
                <h3 style={{ margin: 0, fontSize: "16px", fontWeight: 700 }}>{r.karaoke.name}</h3>
                {getStatusBadge(r)}
              </div>
              <p style={{ margin: "0 0 4px", fontSize: "13px", color: "#666" }}>{r.karaoke.address}</p>
              <p style={{ margin: "0 0 4px", fontSize: "14px" }}>
                🚪 {r.room.name} ({r.room.room_type})
              </p>
              <p style={{ margin: "0 0 4px", fontSize: "14px" }}>
                📅 {formatDate(r.res_date)} {r.start_hour}:00 ~ {r.end_hour}:00
              </p>
              <p style={{ margin: "0 0 8px", fontSize: "14px" }}>
                👥 {r.party_size}명
              </p>
              {isCancellable(r) && (
                <Button
                  variant="secondary"
                  size="sm"
                  onClick={() => setCancelTarget(r)}
                  style={{ color: "#C62828" }}
                >
                  예약 취소
                </Button>
              )}
            </Card>
          ))}
        </div>
      )}

      {/* Cancel Confirmation BottomSheet */}
      <BottomSheet open={!!cancelTarget} onClose={() => setCancelTarget(null)} title="예약 취소">
        {cancelTarget && (
          <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
            <p style={{ margin: 0, fontSize: "14px" }}>
              다음 예약을 취소하시겠습니까?
            </p>
            <div style={{ padding: "12px", background: "#F5F5F5", borderRadius: "8px" }}>
              <p style={{ margin: "0 0 4px", fontSize: "14px", fontWeight: 600 }}>{cancelTarget.karaoke.name}</p>
              <p style={{ margin: "0 0 2px", fontSize: "13px" }}>{cancelTarget.room.name}</p>
              <p style={{ margin: 0, fontSize: "13px" }}>
                {formatDate(cancelTarget.res_date)} {cancelTarget.start_hour}:00 ~ {cancelTarget.end_hour}:00
              </p>
            </div>
            <Button onClick={handleCancel} disabled={cancelling} fullWidth style={{ background: "#C62828", color: "#fff" }}>
              {cancelling ? "취소 중..." : "예약 취소 확인"}
            </Button>
            <Button variant="secondary" onClick={() => setCancelTarget(null)} fullWidth>
              돌아가기
            </Button>
          </div>
        )}
      </BottomSheet>
    </div>
  );
}
