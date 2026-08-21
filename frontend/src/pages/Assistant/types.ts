import type { Karaoke, Reservation } from "../../lib/types";

export interface ChatHistoryEntry {
  role: "user" | "assistant";
  content: string;
}

export interface AssistantChatRequest {
  message: string;
  history: ChatHistoryEntry[];
}

export interface ToolCallInfo {
  name: string;
  args: Record<string, unknown>;
  summary: string;
}

export interface PendingAction {
  action: "create_reservation" | "cancel_reservation";
  args: Record<string, unknown>;
  summary: string;
}

export interface AssistantChatResponse {
  reply: string;
  tool_calls: ToolCallInfo[];
  venues: Karaoke[];
  reservations: Reservation[];
  pending_action: PendingAction | null;
}

export interface AssistantConfirmRequest {
  action: "create_reservation" | "cancel_reservation";
  args: Record<string, unknown>;
}

export interface AssistantConfirmResponse {
  reply: string;
  reservation: Reservation | null;
}

export interface ChatMessage {
  id: string;
  role: "user" | "assistant";
  content: string;
  venues?: Karaoke[];
  reservations?: Reservation[];
  pending_action?: PendingAction | null;
  tool_calls?: ToolCallInfo[];
  confirmed?: boolean;
}
