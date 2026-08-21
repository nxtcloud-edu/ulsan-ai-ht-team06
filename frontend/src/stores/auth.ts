import { User } from "../lib/types";

const STORAGE_KEY = "auth";

interface AuthState {
  token: string;
  user: User;
}

export function getAuth(): AuthState | null {
  const raw = sessionStorage.getItem(STORAGE_KEY);
  if (!raw) return null;
  try {
    return JSON.parse(raw) as AuthState;
  } catch {
    return null;
  }
}

export function setAuth(state: AuthState): void {
  sessionStorage.setItem(STORAGE_KEY, JSON.stringify(state));
}

export function clearAuth(): void {
  sessionStorage.removeItem(STORAGE_KEY);
}

export function getToken(): string | null {
  return getAuth()?.token ?? null;
}

export function getUser(): User | null {
  return getAuth()?.user ?? null;
}
