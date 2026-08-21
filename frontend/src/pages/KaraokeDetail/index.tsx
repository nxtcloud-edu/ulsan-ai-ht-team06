import { useState, useEffect, useCallback } from "react";
import { useParams } from "react-router-dom";
import { api, ApiError } from "../../lib/api";
import type { KaraokeDetail, AvailabilityResponse, Room, Reservation } from "../../lib/types";
import { Button, Card, BottomSheet, Skeleton } from "../../components";

/** Get Asia/Seoul date string for today + offset days */
function getSeoulDate(offset = 0): string {
  const now = new Date();
  const seoul = new Date(now.toLocaleString("en-US", { timeZone: "Asia/Seoul" }));
  seoul.setDate(seoul.getDate() + offset);
  const y = seoul.getFullYear();
  const m = String(seoul.getMonth() + 1).padStart(2, "0");
  const d = String(seoul.getDate()).padStart(2, "0");
  return `${y}-${m}-${d}`;
}

function formatDate(dateStr: string): string {
  const [, m, d] = dateStr.split("-");
  const days = ["일", "월", "화", "수", "목", "금", "토"];
  const dt = new Date(dateStr + "T00:00:00+09:00");
  return `${parseInt(m)}/${parseInt(d)} (${days[dt.getDay()]})`;
}

interface Selection {
  roomId: number;
  hours: number[];
}

export default function KaraokeDetailPage() {
  const { id } = useParams<{ id: string }>();
  const [detail, setDetail] = useState<KaraokeDetail | null>(null);
  const [availability, setAvailability] = useState<AvailabilityResponse | null>(null);
  const [selectedDate, setSelectedDate] = useState(getSeoulDate(0));
  const [selection, setSelection] = useState<Selection | null>(null);
  const [partySize, setPartySize] = useState(1);
  const [showConfirm, setShowConfirm] = useState(false);
  const [loading, setLoading] = useState(true);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [successMsg, setSuccessMsg] = useState<string | null>(null);

  // Date options: today through today+6
  const dateOptions = Array.from({ length: 7 }, (_, i) => getSeoulDate(i));

  useEffect(() => {
    if (!id) return;
    setLoading(true);
    api.get<KaraokeDetail>(`/api/karaokes/${id}`)
      .then(setDetail)
      .catch(() => setError("노래방 정보를 불러올 수 없습니다"))
      .finally(() => setLoading(false));
  }, [id]);

  const fetchAvailability = useCallback(() => {
    if (!id) return;
    api.get<AvailabilityResponse>(`/api/karaokes/${id}/availability?date=${selectedDate}`)
      .then((data) => {
        setAvailability(data);
        setSelection(null);
      })
      .catch(() => {});
  }, [id, selectedDate]);

  useEffect(() => {
    fetchAvailability();
  }, [fetchAvailability]);

  // Build a lookup: roomId -> hour -> status
  function getSlotStatus(roomId: number, hour: number): "available" | "booked" {
    if (!availability) return "available";
    const slot = availability.slots.find((s) => s.room_id === roomId && s.hour === hour);
    return slot?.status ?? "available";
  }

  function isSelected(roomId: number, hour: number): boolean {
    if (!selection) return false;
    return selection.roomId === roomId && selection.hours.includes(hour);
  }

  function handleCellClick(roomId: number, hour: number) {
    if (getSlotStatus(roomId, hour) === "booked") return;

    if (!selection || selection.roomId !== roomId) {
      // Start new selection
      setSelection({ roomId, hours: [hour] });
      return;
    }

    // Same room
    const hours = [...selection.hours];
    if (hours.includes(hour)) {
      // Deselect
      const idx = hours.indexOf(hour);
      hours.splice(idx, 1);
      if (hours.length === 0) {
        setSelection(null);
      } else {
        setSelection({ roomId, hours: hours.sort((a, b) => a - b) });
      }
      return;
    }

    // Add hour - check contiguous and max 3
    const candidate = [...hours, hour].sort((a, b) => a - b);
    if (candidate.length > 3) return;

    // Check contiguous
    for (let i = 1; i < candidate.length; i++) {
      if (candidate[i] !== candidate[i - 1] + 1) return;
    }

    // Check no booked cell in between
    for (const h of candidate) {
      if (getSlotStatus(roomId, h) === "booked") return;
    }

    setSelection({ roomId, hours: candidate });
  }

  function getSelectedRoom(): Room | undefined {
    if (!selection || !detail) return undefined;
    return detail.rooms.find((r) => r.id === selection.roomId);
  }

  function handleConfirmOpen() {
    if (!selection || selection.hours.length === 0) return;
    const room = getSelectedRoom();
    if (room && partySize > room.capacity) {
      setPartySize(room.capacity);
    }
    setShowConfirm(true);
  }

  async function handleSubmit() {
    if (!selection || selection.hours.length === 0) return;
    setSubmitting(true);
    setError(null);
    setSuccessMsg(null);

    const startHour = Math.min(...selection.hours);
    const endHour = Math.max(...selection.hours) + 1;

    try {
      await api.post<Reservation>("/api/reservations", {
        room_id: selection.roomId,
        res_date: selectedDate,
        start_hour: startHour,
        end_hour: endHour,
        party_size: partySize,
      });
      setSuccessMsg("예약이 완료되었습니다!");
      setShowConfirm(false);
      setSelection(null);
      fetchAvailability();
    } catch (err) {
      if (err instanceof ApiError && err.detail === "slot_unavailable") {
        setError("이미 예약된 시간입니다");
      } else {
        setError("예약에 실패했습니다. 다시 시도해주세요.");
      }
      setShowConfirm(false);
    } finally {
      setSubmitting(false);
    }
  }

  if (loading) {
    return (
      <div style={{ padding: "20px", display: "flex", flexDirection: "column", gap: "12px" }}>
        <Skeleton height="32px" width="60%" />
        <Skeleton height="20px" width="80%" />
        <Skeleton height="200px" />
      </div>
    );
  }

  if (!detail) {
    return <div style={{ padding: "20px", textAlign: "center", color: "#888" }}>노래방을 찾을 수 없습니다</div>;
  }

  const { karaoke, rooms } = detail;
  const hours = availability
    ? Array.from({ length: availability.close_hour - availability.open_hour }, (_, i) => availability.open_hour + i)
    : [];

  const selectedRoom = getSelectedRoom();

  return (
    <div style={{ padding: "16px", display: "flex", flexDirection: "column", gap: "16px" }}>
      {/* Venue Info */}
      <Card>
        <h2 style={{ margin: "0 0 8px", fontSize: "20px", fontWeight: 700 }}>{karaoke.name}</h2>
        <p style={{ margin: "0 0 4px", fontSize: "14px", color: "#555" }}>{karaoke.address}</p>
        {karaoke.phone && (
          <p style={{ margin: "0 0 4px", fontSize: "14px", color: "#555" }}>📞 {karaoke.phone}</p>
        )}
        <p style={{ margin: "0 0 4px", fontSize: "14px", color: "#555" }}>
          🕒 {karaoke.open_hour}:00 ~ {karaoke.close_hour}:00
        </p>
        <p style={{ margin: 0, fontSize: "15px", fontWeight: 600, color: "#191600" }}>
          💰 1,000원에 {karaoke.songs_per_1000}곡
        </p>
      </Card>

      {/* Demo Disclaimer */}
      <div style={{ padding: "8px 12px", background: "#FFF3CD", borderRadius: "8px", fontSize: "12px", color: "#856404" }}>
        ⚠️ 데모 전용: 예약은 실제 노래방에 전송되지 않습니다.
      </div>

      {/* Date Selector */}
      <div style={{ display: "flex", gap: "8px", overflowX: "auto", padding: "4px 0" }}>
        {dateOptions.map((date) => (
          <button
            key={date}
            onClick={() => setSelectedDate(date)}
            style={{
              padding: "8px 12px",
              borderRadius: "12px",
              border: "none",
              background: date === selectedDate ? "#FEE500" : "#F5F5F5",
              fontWeight: date === selectedDate ? 700 : 400,
              fontSize: "13px",
              whiteSpace: "nowrap",
              cursor: "pointer",
              fontFamily: "inherit",
            }}
          >
            {formatDate(date)}
          </button>
        ))}
      </div>

      {/* Availability Grid */}
      {availability && (
        <div style={{ overflowX: "auto" }}>
          <table style={{ borderCollapse: "collapse", width: "100%", fontSize: "12px" }}>
            <thead>
              <tr>
                <th style={{ padding: "6px 8px", textAlign: "left", position: "sticky", left: 0, background: "#fff", zIndex: 1 }}>방</th>
                {hours.map((h) => (
                  <th key={h} style={{ padding: "6px 4px", textAlign: "center", minWidth: "36px" }}>
                    {h}시
                  </th>
                ))}
              </tr>
            </thead>
            <tbody>
              {rooms.map((room) => (
                <tr key={room.id}>
                  <td style={{ padding: "6px 8px", fontWeight: 600, whiteSpace: "nowrap", position: "sticky", left: 0, background: "#fff", zIndex: 1 }}>
                    {room.name}
                    <br />
                    <span style={{ fontSize: "11px", fontWeight: 400, color: "#888" }}>
                      {room.capacity}명
                    </span>
                  </td>
                  {hours.map((h) => {
                    const status = getSlotStatus(room.id, h);
                    const selected = isSelected(room.id, h);
                    return (
                      <td
                        key={h}
                        onClick={() => handleCellClick(room.id, h)}
                        style={{
                          padding: "4px",
                          textAlign: "center",
                          cursor: status === "booked" ? "not-allowed" : "pointer",
                          background: selected ? "#FEE500" : status === "booked" ? "#E0E0E0" : "#F9FBE7",
                          borderRadius: "4px",
                          border: "1px solid #eee",
                          color: status === "booked" ? "#999" : "#191600",
                          userSelect: "none",
                        }}
                        aria-label={`${room.name} ${h}시 ${status === "booked" ? "예약됨" : selected ? "선택됨" : "선택 가능"}`}
                      >
                        {status === "booked" ? "✕" : selected ? "●" : "○"}
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {/* Selection Summary and Party Size */}
      {selection && selection.hours.length > 0 && (
        <Card>
          <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
            <div>
              <span style={{ fontSize: "14px", fontWeight: 600 }}>
                {selectedRoom?.name} | {Math.min(...selection.hours)}:00 ~ {Math.max(...selection.hours) + 1}:00
                ({selection.hours.length}시간)
              </span>
            </div>
            <div style={{ display: "flex", alignItems: "center", gap: "8px" }}>
              <label style={{ fontSize: "14px" }}>인원수:</label>
              <input
                type="number"
                min={1}
                max={selectedRoom?.capacity ?? 10}
                value={partySize}
                onChange={(e) => {
                  const val = Math.max(1, Math.min(selectedRoom?.capacity ?? 10, Number(e.target.value)));
                  setPartySize(val);
                }}
                style={{
                  width: "60px",
                  padding: "6px 8px",
                  border: "1px solid #ddd",
                  borderRadius: "8px",
                  fontSize: "14px",
                  fontFamily: "inherit",
                }}
              />
              <span style={{ fontSize: "12px", color: "#888" }}>/ 최대 {selectedRoom?.capacity}명</span>
            </div>
            <Button onClick={handleConfirmOpen} fullWidth>
              예약하기
            </Button>
          </div>
        </Card>
      )}

      {/* Error/Success Messages */}
      {error && (
        <div style={{ padding: "12px", background: "#FFEBEE", borderRadius: "8px", fontSize: "14px", color: "#C62828", textAlign: "center" }}>
          {error}
        </div>
      )}
      {successMsg && (
        <div style={{ padding: "12px", background: "#E8F5E9", borderRadius: "8px", fontSize: "14px", color: "#2E7D32", textAlign: "center" }}>
          {successMsg}
        </div>
      )}

      {/* Confirmation BottomSheet */}
      <BottomSheet open={showConfirm} onClose={() => setShowConfirm(false)} title="예약 확인">
        {selection && (
          <div style={{ display: "flex", flexDirection: "column", gap: "12px" }}>
            <p style={{ margin: 0, fontSize: "14px" }}>
              <strong>날짜:</strong> {formatDate(selectedDate)}
            </p>
            <p style={{ margin: 0, fontSize: "14px" }}>
              <strong>방:</strong> {selectedRoom?.name}
            </p>
            <p style={{ margin: 0, fontSize: "14px" }}>
              <strong>시간:</strong> {Math.min(...selection.hours)}:00 ~ {Math.max(...selection.hours) + 1}:00
            </p>
            <p style={{ margin: 0, fontSize: "14px" }}>
              <strong>인원:</strong> {partySize}명
            </p>
            <div style={{ marginTop: "8px", padding: "8px", background: "#FFF3CD", borderRadius: "8px", fontSize: "12px", color: "#856404" }}>
              ⚠️ 이 예약은 실제 노래방에 전송되지 않습니다.
            </div>
            <Button onClick={handleSubmit} disabled={submitting} fullWidth>
              {submitting ? "예약 중..." : "확인"}
            </Button>
            <Button variant="secondary" onClick={() => setShowConfirm(false)} fullWidth>
              취소
            </Button>
          </div>
        )}
      </BottomSheet>
    </div>
  );
}
