import React, { useState, useRef, useEffect } from "react";
import { useNavigate } from "react-router-dom";
import { api, ApiError } from "../../lib/api";
import type { Karaoke, Reservation } from "../../lib/types";
import { Card, Badge, Button, EmptyState, Skeleton } from "../../components";
import type {
  ChatMessage,
  ChatHistoryEntry,
  AssistantChatResponse,
  AssistantConfirmResponse,
  PendingAction,
  ToolCallInfo,
} from "./types";

const EXAMPLE_PROMPTS = [
  "1,000원에 3곡인 가까운 노래방 추천해줘",
  "내일 저녁 8시에 2시간 2인으로 예약해줘",
  "내 예약 알려줘",
];

const ERROR_MESSAGES: Record<string, string> = {
  assistant_unavailable: "AI 어시스턴트가 현재 사용 불가합니다. 다른 기능은 정상적으로 이용 가능합니다.",
  slot_unavailable: "이미 예약된 시간입니다",
  reservation_already_started: "이미 시작된 예약은 변경할 수 없습니다",
  reservation_already_cancelled: "이미 취소된 예약입니다",
  reservation_forbidden: "본인의 예약만 관리할 수 있습니다",
  date_out_of_range: "예약 가능한 날짜 범위를 벗어났습니다",
  customer_required: "고객 계정으로 로그인해주세요",
};

function getErrorMessage(err: unknown): string {
  if (err instanceof ApiError) {
    return ERROR_MESSAGES[err.detail] || err.detail || "오류가 발생했습니다";
  }
  return "네트워크 오류가 발생했습니다";
}

function genId(): string {
  return Date.now().toString(36) + Math.random().toString(36).slice(2, 8);
}

export default function AssistantPage() {
  const navigate = useNavigate();
  const [messages, setMessages] = useState<ChatMessage[]>([]);
  const [input, setInput] = useState("");
  const [loading, setLoading] = useState(false);
  const messagesEndRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);

  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: "smooth" });
  }, [messages, loading]);

  function buildHistory(): ChatHistoryEntry[] {
    return messages
      .filter((m) => !m.confirmed)
      .map((m) => ({ role: m.role, content: m.content }));
  }

  async function handleSend(text?: string) {
    const msg = (text ?? input).trim();
    if (!msg || loading) return;
    setInput("");

    const userMsg: ChatMessage = { id: genId(), role: "user", content: msg };
    setMessages((prev) => [...prev, userMsg]);
    setLoading(true);

    try {
      const history = buildHistory();
      const res = await api.post<AssistantChatResponse>("/api/assistant/chat", {
        message: msg,
        history,
      });

      const assistantMsg: ChatMessage = {
        id: genId(),
        role: "assistant",
        content: res.reply,
        venues: res.venues?.length ? res.venues : undefined,
        reservations: res.reservations?.length ? res.reservations : undefined,
        pending_action: res.pending_action ?? undefined,
        tool_calls: res.tool_calls?.length ? res.tool_calls : undefined,
      };
      setMessages((prev) => [...prev, assistantMsg]);
    } catch (err) {
      const errorContent = getErrorMessage(err);
      const errMsg: ChatMessage = {
        id: genId(),
        role: "assistant",
        content: errorContent,
      };
      setMessages((prev) => [...prev, errMsg]);
    } finally {
      setLoading(false);
      inputRef.current?.focus();
    }
  }

  async function handleConfirm(msgId: string, action: PendingAction) {
    setLoading(true);
    try {
      const res = await api.post<AssistantConfirmResponse>("/api/assistant/confirm", {
        action: action.action,
        args: action.args,
      });

      // Mark the pending action as confirmed
      setMessages((prev) =>
        prev.map((m) => (m.id === msgId ? { ...m, confirmed: true } : m))
      );

      // Add confirmation message
      const confirmMsg: ChatMessage = {
        id: genId(),
        role: "assistant",
        content: res.reply,
        reservations: res.reservation ? [res.reservation] : undefined,
      };
      setMessages((prev) => [...prev, confirmMsg]);
    } catch (err) {
      const errorContent = getErrorMessage(err);
      const errMsg: ChatMessage = {
        id: genId(),
        role: "assistant",
        content: errorContent,
      };
      setMessages((prev) => [...prev, errMsg]);
    } finally {
      setLoading(false);
    }
  }

  function handleCancel(msgId: string) {
    setMessages((prev) =>
      prev.map((m) => (m.id === msgId ? { ...m, confirmed: true } : m))
    );
    const cancelMsg: ChatMessage = {
      id: genId(),
      role: "assistant",
      content: "취소했습니다. 다른 도움이 필요하시면 말씀해주세요!",
    };
    setMessages((prev) => [...prev, cancelMsg]);
  }

  function handleKeyDown(e: React.KeyboardEvent) {
    if (e.key === "Enter" && !e.shiftKey) {
      e.preventDefault();
      handleSend();
    }
  }

  // Empty state
  if (messages.length === 0 && !loading) {
    return (
      <div style={{ display: "flex", flexDirection: "column", height: "100%" }}>
        <div style={{ flex: 1, display: "flex", flexDirection: "column", justifyContent: "center" }}>
          <EmptyState
            icon="🤖"
            title="AI 어시스턴트"
            description="노래방 검색, 예약, 취소를 대화로 해보세요"
          />
          <div style={{ display: "flex", flexDirection: "column", gap: "8px", padding: "0 8px", marginTop: "16px" }}>
            {EXAMPLE_PROMPTS.map((prompt) => (
              <button
                key={prompt}
                onClick={() => handleSend(prompt)}
                style={{
                  background: "#fff",
                  border: "1px solid #eee",
                  borderRadius: "12px",
                  padding: "12px 16px",
                  fontSize: "14px",
                  color: "#191600",
                  cursor: "pointer",
                  textAlign: "left",
                  fontFamily: "inherit",
                  transition: "background 0.15s",
                }}
                onMouseOver={(e) => (e.currentTarget.style.background = "#FFFDE6")}
                onMouseOut={(e) => (e.currentTarget.style.background = "#fff")}
              >
                💬 {prompt}
              </button>
            ))}
          </div>
          <p style={{
            textAlign: "center",
            fontSize: "11px",
            color: "#999",
            marginTop: "20px",
            padding: "0 16px",
          }}>
            ⚠️ 데모입니다. 예약은 실제 업소에 전달되지 않습니다.
          </p>
        </div>
        {/* Input area */}
        <div style={{
          display: "flex",
          gap: "8px",
          padding: "12px 0 0",
          borderTop: "1px solid #eee",
          marginTop: "16px",
        }}>
          <input
            ref={inputRef}
            value={input}
            onChange={(e) => setInput(e.target.value)}
            onKeyDown={handleKeyDown}
            placeholder="메시지를 입력하세요..."
            disabled={loading}
            style={{
              flex: 1,
              border: "1px solid #ddd",
              borderRadius: "12px",
              padding: "12px 16px",
              fontSize: "14px",
              fontFamily: "inherit",
              outline: "none",
            }}
          />
          <Button
            onClick={() => handleSend()}
            disabled={!input.trim() || loading}
            size="md"
          >
            전송
          </Button>
        </div>
      </div>
    );
  }

  return (
    <div style={{ display: "flex", flexDirection: "column", height: "100%", minHeight: 0 }}>
      {/* Messages */}
      <div style={{ flex: 1, overflow: "auto", display: "flex", flexDirection: "column", gap: "12px", paddingBottom: "12px" }}>
        {messages.map((msg) => (
          <div key={msg.id}>
            {/* Message bubble */}
            <div style={{
              display: "flex",
              justifyContent: msg.role === "user" ? "flex-end" : "flex-start",
            }}>
              <div style={{
                maxWidth: "85%",
                padding: "10px 14px",
                borderRadius: msg.role === "user" ? "16px 16px 4px 16px" : "16px 16px 16px 4px",
                background: msg.role === "user" ? "#FEE500" : "#fff",
                color: "#191600",
                fontSize: "14px",
                lineHeight: "1.5",
                boxShadow: "0 1px 4px rgba(0,0,0,0.06)",
                whiteSpace: "pre-wrap",
                wordBreak: "break-word",
              }}>
                {msg.content}
              </div>
            </div>

            {/* Tool calls badges */}
            {msg.tool_calls && msg.tool_calls.length > 0 && (
              <div style={{ display: "flex", gap: "4px", flexWrap: "wrap", marginTop: "6px", paddingLeft: "4px" }}>
                {msg.tool_calls.map((tc, i) => (
                  <span key={i} style={{
                    fontSize: "11px",
                    color: "#888",
                    background: "#f5f5f5",
                    borderRadius: "8px",
                    padding: "2px 8px",
                  }}>
                    🔧 {tc.summary}
                  </span>
                ))}
              </div>
            )}

            {/* Venue cards */}
            {msg.venues && msg.venues.length > 0 && (
              <div style={{ display: "flex", flexDirection: "column", gap: "8px", marginTop: "8px" }}>
                {msg.venues.map((v) => (
                  <VenueCard key={v.id} venue={v} onClick={() => navigate(`/karaoke/${v.id}`)} />
                ))}
              </div>
            )}

            {/* Reservation cards */}
            {msg.reservations && msg.reservations.length > 0 && (
              <div style={{ display: "flex", flexDirection: "column", gap: "8px", marginTop: "8px" }}>
                {msg.reservations.map((r) => (
                  <ReservationCard key={r.id} reservation={r} />
                ))}
              </div>
            )}

            {/* Pending action confirmation */}
            {msg.pending_action && !msg.confirmed && (
              <ConfirmationCard
                action={msg.pending_action}
                onConfirm={() => handleConfirm(msg.id, msg.pending_action!)}
                onCancel={() => handleCancel(msg.id)}
                disabled={loading}
              />
            )}
          </div>
        ))}

        {/* Loading indicator */}
        {loading && (
          <div style={{ display: "flex", justifyContent: "flex-start" }}>
            <div style={{ maxWidth: "70%" }}>
              <Skeleton width="200px" height="36px" borderRadius="16px" />
            </div>
          </div>
        )}
        <div ref={messagesEndRef} />
      </div>

      {/* Input area */}
      <div style={{
        display: "flex",
        gap: "8px",
        padding: "12px 0 0",
        borderTop: "1px solid #eee",
      }}>
        <input
          ref={inputRef}
          value={input}
          onChange={(e) => setInput(e.target.value)}
          onKeyDown={handleKeyDown}
          placeholder="메시지를 입력하세요..."
          disabled={loading}
          style={{
            flex: 1,
            border: "1px solid #ddd",
            borderRadius: "12px",
            padding: "12px 16px",
            fontSize: "14px",
            fontFamily: "inherit",
            outline: "none",
          }}
        />
        <Button
          onClick={() => handleSend()}
          disabled={!input.trim() || loading}
          size="md"
        >
          전송
        </Button>
      </div>

      {/* Demo disclaimer */}
      <p style={{
        textAlign: "center",
        fontSize: "11px",
        color: "#999",
        marginTop: "8px",
        padding: 0,
      }}>
        ⚠️ 데모 — 예약은 실제 업소에 전달되지 않습니다
      </p>
    </div>
  );
}

/* ─── Sub-components ─── */

function VenueCard({ venue, onClick }: { venue: Karaoke; onClick: () => void }) {
  return (
    <Card onClick={onClick}>
      <div style={{ display: "flex", gap: "12px" }}>
        <div style={{ flex: 1, minWidth: 0 }}>
          <div style={{ fontWeight: 600, fontSize: "14px", marginBottom: "4px", color: "#191600" }}>
            {venue.name}
          </div>
          <div style={{ fontSize: "12px", color: "#888", marginBottom: "6px" }}>
            {venue.address}
          </div>
          <div style={{ display: "flex", gap: "6px", flexWrap: "wrap", alignItems: "center" }}>
            <Badge>1,000원에 {venue.songs_per_1000}곡</Badge>
            {venue.distance_km !== undefined && (
              <span style={{ fontSize: "12px", color: "#888" }}>{venue.distance_km}km</span>
            )}
            {venue.available_rooms !== undefined && (
              <span style={{ fontSize: "12px", color: venue.available_rooms > 0 ? "#16a34a" : "#e53e3e" }}>
                {venue.available_rooms > 0 ? `${venue.available_rooms}실 이용가능` : "만실"}
              </span>
            )}
          </div>
        </div>
      </div>
    </Card>
  );
}

function ReservationCard({ reservation }: { reservation: Reservation }) {
  const statusColor = reservation.status === "booked" ? "#16a34a" : "#e53e3e";
  const statusBg = reservation.status === "booked" ? "#dcfce7" : "#fee2e2";
  const statusLabel = reservation.status === "booked" ? "예약됨" : "취소됨";

  return (
    <Card>
      <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start" }}>
        <div>
          <div style={{ fontWeight: 600, fontSize: "14px", marginBottom: "2px" }}>
            {reservation.karaoke.name}
          </div>
          <div style={{ fontSize: "12px", color: "#888", marginBottom: "4px" }}>
            {reservation.room.name} · {reservation.party_size}인
          </div>
          <div style={{ fontSize: "13px", color: "#191600" }}>
            {reservation.res_date} {reservation.start_hour}:00~{reservation.end_hour}:00
          </div>
        </div>
        <Badge bg={statusBg} color={statusColor}>{statusLabel}</Badge>
      </div>
    </Card>
  );
}

function ConfirmationCard({
  action,
  onConfirm,
  onCancel,
  disabled,
}: {
  action: PendingAction;
  onConfirm: () => void;
  onCancel: () => void;
  disabled: boolean;
}) {
  return (
    <Card style={{ marginTop: "8px", border: "1px solid #FEE500" }}>
      <div style={{ fontSize: "14px", marginBottom: "12px", lineHeight: "1.5" }}>
        {action.summary}
      </div>
      <div style={{ display: "flex", gap: "8px" }}>
        <Button size="sm" onClick={onConfirm} disabled={disabled} style={{ flex: 1 }}>
          확인
        </Button>
        <Button size="sm" variant="secondary" onClick={onCancel} disabled={disabled} style={{ flex: 1 }}>
          취소
        </Button>
      </div>
    </Card>
  );
}
