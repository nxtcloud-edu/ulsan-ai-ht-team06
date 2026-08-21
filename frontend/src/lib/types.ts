// API type definitions matching spec section 8

export interface User {
  id: number;
  username: string;
  nickname: string;
  role: "customer" | "owner";
  karaoke_id: number | null;
}

export interface LoginResponse {
  token: string;
  user: User;
}

export interface Karaoke {
  id: number;
  name: string;
  address: string;
  lat: number;
  lng: number;
  phone: string | null;
  open_hour: number;
  close_hour: number;
  thumbnail: string;
  coin_price: number;
  songs_per_1000: number;
  distance_km?: number;
  available_rooms?: number;
}

export interface Room {
  id: number;
  name: string;
  room_type: "small" | "medium" | "party";
  capacity: number;
}

export interface KaraokeDetail {
  karaoke: Omit<Karaoke, "distance_km" | "available_rooms">;
  rooms: Room[];
}

export interface AvailabilitySlot {
  room_id: number;
  hour: number;
  status: "available" | "booked";
}

export interface AvailabilityResponse {
  date: string;
  open_hour: number;
  close_hour: number;
  slots: AvailabilitySlot[];
}

export interface ReservationKaraoke {
  id: number;
  name: string;
  address: string;
}

export interface Reservation {
  id: number;
  res_date: string;
  start_hour: number;
  end_hour: number;
  party_size: number;
  status: "booked" | "cancelled";
  room: Room;
  karaoke: ReservationKaraoke;
}

export interface BattleParticipant {
  reservation_id: number;
  user_id: number;
  nickname: string;
  room_id: number;
  room_name: string;
  score: number | null;
}

export interface Battle {
  id: number;
  status: "pending" | "accepted" | "finished";
  challenger: BattleParticipant;
  opponent: BattleParticipant;
  winner_res_id: number | null;
  is_tie: boolean | null;
}

export interface BattleCandidate {
  opponent_res_id: number;
  nickname: string;
  room_id: number;
  room_name: string;
  start_hour: number;
  end_hour: number;
}

export interface BattlesMe {
  incoming: Battle[];
  outgoing: Battle[];
  active: Battle[];
}

export interface TopSong {
  rank: number;
  song_number: string;
  title: string;
  artist: string;
  play_count: number;
  avg_score: number;
}

export interface DailyScore {
  date: string;
  avg_score: number | null;
  play_count: number;
}

export interface RevenueByHour {
  hour: number;
  play_count: number;
  estimated_revenue: number;
}

export interface TimelineEntry {
  reservation_id: number;
  room_id: number;
  room_name: string;
  nickname: string;
  start_hour: number;
  end_hour: number;
  party_size: number;
  status: string;
}

export interface OwnerDashboard {
  today_reservation_count: number;
  occupancy_rate: number;
  avg_score_7d: number | null;
  total_plays_7d: number;
  top_songs: TopSong[];
  daily_scores: DailyScore[];
  revenue_by_hour: RevenueByHour[];
  today_timeline: TimelineEntry[];
}

export interface ApiError {
  detail: string;
}
