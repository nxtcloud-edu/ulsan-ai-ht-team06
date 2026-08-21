-- 06_activity.sql: Reservations and play logs
-- Uses CURRENT_DATE and NOW() AT TIME ZONE for dynamic dates

-- Historical reservations for past 6 days
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 14, 16, 2, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (2, 2, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 15, 17, 2, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (3, 1, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 20, 22, 3, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (4, 2, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 20, 23, 4, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 21, 23, 4, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (6, 1, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 20, 22, 6, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-6 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '6 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-5 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '5 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-4 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '4 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-3 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '3 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-2 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '2 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 18, 20, 2, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 19, 21, 2, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 20, 22, 2, 'booked', NOW() - INTERVAL '1 days');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status, created_at)
  VALUES (21, 1, (CURRENT_DATE + INTERVAL '-1 days')::DATE, 20, 23, 2, 'booked', NOW() - INTERVAL '1 days');

-- Historical play logs
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (1, 1, 1, 7, 81, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '14 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (1, 1, 1, 12, 77, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '14 hours 37 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (2, 1, 2, 8, 86, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '15 hours 35 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (2, 1, 2, 18, 82, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '16 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (2, 1, 2, 34, 72, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '15 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (3, 1, 1, 27, 79, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (3, 1, 1, 3, 89, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (3, 1, 1, 3, 88, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (3, 1, 1, 13, 90, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (3, 1, 1, 29, 84, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (4, 1, 2, 2, 87, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (4, 1, 2, 3, 70, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (4, 1, 2, 16, 82, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 44 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (4, 1, 2, 47, 87, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 38 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (4, 1, 2, 40, 84, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 20, 81, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 9, 85, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 25 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 2, 86, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 13 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 31, 91, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 16 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 5, 79, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 43, 81, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 32 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (5, 1, 3, 54, 87, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (6, 1, 1, 2, 86, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 24 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (6, 1, 1, 35, 78, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 35 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (6, 1, 1, 6, 83, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 49 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (6, 1, 1, 13, 82, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (6, 1, 1, 1, 96, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 32 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (7, 1, 1, 38, 78, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '14 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (7, 1, 1, 46, 79, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '14 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (8, 1, 2, 54, 90, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '15 hours 34 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (8, 1, 2, 55, 93, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '16 hours 31 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (8, 1, 2, 7, 75, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '15 hours 23 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 2, 95, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 10, 74, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 8 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 41, 88, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 13 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 54, 91, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 3, 78, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (9, 1, 1, 3, 87, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 37 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 2, 94, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 1, 85, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 23, 82, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 42, 81, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '22 hours 30 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 4, 86, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 33, 81, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (10, 1, 2, 9, 76, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 3 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 57, 70, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 5, 79, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '22 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 1, 86, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '22 hours 51 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 41, 92, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 5 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 60, 90, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 10 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (11, 1, 3, 36, 86, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 10 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 4, 90, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 50 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 24, 71, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 2, 92, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 37 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 9, 84, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 32 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 39, 82, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 3 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (12, 1, 1, 11, 86, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 43 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (13, 1, 1, 31, 80, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '14 hours 36 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (13, 1, 1, 21, 80, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '14 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (14, 1, 2, 22, 81, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '15 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (14, 1, 2, 51, 80, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '15 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (14, 1, 2, 47, 86, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '16 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 10, 93, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 38, 85, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 8 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 10, 89, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 28 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 51, 81, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 57, 84, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (15, 1, 1, 2, 84, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (16, 1, 2, 15, 83, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 21 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (16, 1, 2, 3, 93, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 31 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (16, 1, 2, 1, 90, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 2 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (16, 1, 2, 2, 88, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 16 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (16, 1, 2, 4, 78, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (17, 1, 3, 50, 82, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 34 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (17, 1, 3, 3, 82, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 2 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (17, 1, 3, 1, 83, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 13 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (17, 1, 3, 48, 93, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (17, 1, 3, 21, 91, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 51 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (18, 1, 1, 7, 90, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 51 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (18, 1, 1, 53, 97, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (18, 1, 1, 1, 83, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (18, 1, 1, 4, 86, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 19 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (18, 1, 1, 20, 86, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 21 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (19, 1, 1, 10, 90, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '15 hours 22 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (19, 1, 1, 47, 72, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '15 hours 1 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (19, 1, 1, 13, 81, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '15 hours 11 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (20, 1, 2, 8, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '16 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (20, 1, 2, 44, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '15 hours 24 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (20, 1, 2, 42, 82, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '16 hours 0 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 40, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 23 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 48, 92, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 38, 80, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 31, 82, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 30, 77, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 31, 84, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 13 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (21, 1, 1, 43, 84, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 19, 74, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 10 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 24, 84, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 27, 97, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 43 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 2, 93, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 1 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 4, 77, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (22, 1, 2, 42, 78, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 31, 85, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 12, 93, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 5, 77, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 4, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 45, 90, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 34, 73, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (23, 1, 3, 34, 84, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 49 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 21, 89, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 28 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 3, 85, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 8 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 4, 90, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 4, 78, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 3 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 4, 89, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 49 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 50, 97, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 30 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (24, 1, 1, 3, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (25, 1, 1, 60, 90, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '14 hours 31 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (25, 1, 1, 20, 74, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '15 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (25, 1, 1, 37, 87, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '15 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (26, 1, 2, 59, 82, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '16 hours 8 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (26, 1, 2, 45, 70, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '15 hours 5 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 35, 82, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 3 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 3, 86, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 59, 90, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 16 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 36, 92, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 55, 85, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 2, 85, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (27, 1, 1, 1, 86, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 3, 89, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 2, 92, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 6 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 25, 73, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 25 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 18, 78, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 37 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 46, 85, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 57, 94, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 50 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (28, 1, 2, 56, 92, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 23 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (29, 1, 3, 27, 86, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (29, 1, 3, 37, 97, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (29, 1, 3, 2, 94, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (29, 1, 3, 40, 86, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 20 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (29, 1, 3, 59, 78, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 4, 76, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 1 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 26, 81, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 31 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 3, 78, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 35 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 2, 95, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 37, 80, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 41 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (30, 1, 1, 34, 83, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 5 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (31, 1, 1, 20, 78, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '15 hours 30 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (31, 1, 1, 41, 84, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '15 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (31, 1, 1, 53, 76, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '15 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (32, 1, 2, 22, 80, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '15 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (32, 1, 2, 52, 83, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '15 hours 12 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (32, 1, 2, 19, 84, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '16 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 54, 80, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 2, 84, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 11 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 5, 86, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 35 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 2, 86, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 6 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 42, 83, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 11 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 22, 91, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (33, 1, 1, 31, 77, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (34, 1, 2, 25, 85, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (34, 1, 2, 4, 76, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 49 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (34, 1, 2, 34, 78, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 19 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (34, 1, 2, 33, 82, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (34, 1, 2, 2, 92, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 13 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 16, 85, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 0 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 50, 92, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 18 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 3, 82, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 22, 75, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 2, 77, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (35, 1, 3, 3, 74, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 28 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (36, 1, 1, 25, 80, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 28 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (36, 1, 1, 1, 71, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (36, 1, 1, 3, 89, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (36, 1, 1, 23, 85, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 48 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (36, 1, 1, 36, 78, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 11 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (37, 2, 1, 28, 82, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '19 hours 5 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (37, 2, 1, 31, 79, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '18 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (37, 2, 1, 11, 88, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '19 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (37, 2, 1, 45, 72, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '19 hours 52 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (37, 2, 1, 49, 83, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '18 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (38, 3, 2, 21, 82, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (38, 3, 2, 33, 86, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '19 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (38, 3, 2, 56, 76, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '19 hours 33 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (39, 4, 3, 40, 81, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (39, 4, 3, 29, 83, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 18 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (39, 4, 3, 29, 78, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '21 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (39, 4, 3, 2, 92, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 45 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (40, 5, 1, 20, 81, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 0 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (40, 5, 1, 36, 78, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '20 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (40, 5, 1, 8, 85, ((CURRENT_DATE + INTERVAL '-6 days')::DATE + INTERVAL '22 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (41, 2, 1, 32, 88, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '19 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (41, 2, 1, 54, 80, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '19 hours 30 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (41, 2, 1, 16, 79, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '18 hours 38 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (42, 3, 2, 48, 84, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '19 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (42, 3, 2, 5, 80, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 21 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (42, 3, 2, 60, 95, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 52 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (42, 3, 2, 1, 81, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (42, 3, 2, 10, 88, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 34 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (43, 4, 3, 23, 77, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (43, 4, 3, 60, 93, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (43, 4, 3, 13, 88, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (43, 4, 3, 55, 82, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 2 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (44, 5, 1, 48, 70, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '21 hours 24 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (44, 5, 1, 43, 85, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '22 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (44, 5, 1, 32, 86, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '22 hours 21 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (44, 5, 1, 56, 82, ((CURRENT_DATE + INTERVAL '-5 days')::DATE + INTERVAL '20 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (45, 2, 1, 7, 75, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '18 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (45, 2, 1, 56, 81, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '18 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (45, 2, 1, 31, 84, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '19 hours 41 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (45, 2, 1, 6, 77, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '19 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (46, 3, 2, 55, 70, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (46, 3, 2, 35, 79, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '19 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (46, 3, 2, 5, 84, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (46, 3, 2, 48, 93, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '19 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (46, 3, 2, 7, 83, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '19 hours 28 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (47, 4, 3, 45, 72, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 1 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (47, 4, 3, 3, 81, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 23 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (47, 4, 3, 28, 85, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 15 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (48, 5, 1, 27, 71, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '20 hours 11 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (48, 5, 1, 6, 78, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (48, 5, 1, 25, 79, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '22 hours 9 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (48, 5, 1, 15, 79, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (48, 5, 1, 17, 72, ((CURRENT_DATE + INTERVAL '-4 days')::DATE + INTERVAL '21 hours 18 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (49, 2, 1, 35, 85, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '18 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (49, 2, 1, 29, 99, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (49, 2, 1, 28, 75, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (49, 2, 1, 55, 74, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 6 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (49, 2, 1, 16, 99, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 36 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (50, 3, 2, 37, 79, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (50, 3, 2, 43, 93, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (50, 3, 2, 1, 73, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '19 hours 38 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (50, 3, 2, 48, 78, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (51, 4, 3, 50, 85, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (51, 4, 3, 41, 73, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (51, 4, 3, 17, 78, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (51, 4, 3, 7, 72, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 19 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (52, 5, 1, 3, 73, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '20 hours 18 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (52, 5, 1, 21, 77, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '22 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (52, 5, 1, 12, 86, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 33 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (52, 5, 1, 33, 94, ((CURRENT_DATE + INTERVAL '-3 days')::DATE + INTERVAL '21 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (53, 2, 1, 17, 97, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '19 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (53, 2, 1, 56, 74, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '19 hours 51 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (53, 2, 1, 8, 80, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '18 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (54, 3, 2, 47, 83, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (54, 3, 2, 52, 80, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 0 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (54, 3, 2, 17, 81, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '19 hours 29 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (54, 3, 2, 24, 78, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 52 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (54, 3, 2, 41, 73, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 6 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (55, 4, 3, 15, 73, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (55, 4, 3, 15, 84, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 40 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (55, 4, 3, 53, 72, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 7 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (55, 4, 3, 9, 85, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 2 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (55, 4, 3, 20, 86, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '20 hours 34 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (56, 5, 1, 25, 82, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '21 hours 23 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (56, 5, 1, 43, 93, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (56, 5, 1, 38, 79, ((CURRENT_DATE + INTERVAL '-2 days')::DATE + INTERVAL '22 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (57, 2, 1, 57, 80, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '19 hours 39 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (57, 2, 1, 27, 84, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '19 hours 2 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (57, 2, 1, 45, 77, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '18 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (58, 3, 2, 7, 88, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 34 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (58, 3, 2, 58, 89, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (58, 3, 2, 13, 82, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '19 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (58, 3, 2, 53, 73, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '19 hours 3 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (59, 4, 3, 16, 85, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 50 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (59, 4, 3, 37, 86, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 37 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (59, 4, 3, 14, 95, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 21 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (59, 4, 3, 50, 92, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 17 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (60, 5, 1, 9, 95, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '22 hours 16 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (60, 5, 1, 52, 87, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '20 hours 8 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (60, 5, 1, 1, 92, ((CURRENT_DATE + INTERVAL '-1 days')::DATE + INTERVAL '21 hours 50 minutes')::TIMESTAMPTZ);

-- Today: dynamic battle fixture (IDs 61, 62)
DO $$
DECLARE
  seoul_hour INT := EXTRACT(HOUR FROM NOW() AT TIME ZONE 'Asia/Seoul')::INT;
  s1 INT; e1 INT; s2 INT; e2 INT;
BEGIN
  IF seoul_hour <= 1 THEN
    s1 := 0; e1 := 3; s2 := 0; e2 := 3;
  ELSIF seoul_hour >= 22 THEN
    s1 := 21; e1 := 24; s2 := 21; e2 := 24;
  ELSE
    s1 := seoul_hour - 1; e1 := seoul_hour + 2;
    s2 := seoul_hour; e2 := seoul_hour + 2;
  END IF;
  INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
    VALUES (1, 1, CURRENT_DATE, s1, e1, 2, 'booked');
  INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
    VALUES (3, 2, CURRENT_DATE, s2, e2, 2, 'booked');
END $$;

-- Today additional venue 1 reservations (IDs 63-69)
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (4, 3, CURRENT_DATE, 10, 12, 3, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (5, 1, CURRENT_DATE, 14, 16, 4, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (6, 2, CURRENT_DATE, 16, 18, 5, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (4, 1, CURRENT_DATE, 20, 23, 4, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (5, 3, CURRENT_DATE, 20, 22, 4, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (6, 1, CURRENT_DATE, 20, 22, 6, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (2, 3, CURRENT_DATE, 8, 10, 2, 'booked');

-- Today other venue reservations (IDs 70-76)
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (7, 1, CURRENT_DATE, 12, 14, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (8, 2, CURRENT_DATE, 14, 16, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (12, 3, CURRENT_DATE, 18, 20, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (16, 1, CURRENT_DATE, 16, 18, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (21, 2, CURRENT_DATE, 19, 21, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (25, 3, CURRENT_DATE, 20, 22, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (30, 1, CURRENT_DATE, 14, 16, 2, 'booked');

-- Future reservations (IDs 77-82)
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (1, 1, (CURRENT_DATE + INTERVAL '1 days')::DATE, 14, 16, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (3, 2, (CURRENT_DATE + INTERVAL '2 days')::DATE, 18, 20, 3, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (5, 3, (CURRENT_DATE + INTERVAL '3 days')::DATE, 20, 22, 4, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (7, 1, (CURRENT_DATE + INTERVAL '4 days')::DATE, 10, 12, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (12, 2, (CURRENT_DATE + INTERVAL '5 days')::DATE, 14, 16, 2, 'booked');
INSERT INTO reservations (room_id, user_id, res_date, start_hour, end_hour, party_size, status)
  VALUES (16, 3, (CURRENT_DATE + INTERVAL '6 days')::DATE, 16, 18, 2, 'booked');

-- Today play logs for owner venue evening peak
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (66, 1, 1, 7, 85, (CURRENT_DATE + INTERVAL '22 hours 26 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (66, 1, 1, 53, 86, (CURRENT_DATE + INTERVAL '20 hours 30 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (66, 1, 1, 29, 82, (CURRENT_DATE + INTERVAL '22 hours 14 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (66, 1, 1, 8, 84, (CURRENT_DATE + INTERVAL '22 hours 50 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 35, 84, (CURRENT_DATE + INTERVAL '21 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 49, 83, (CURRENT_DATE + INTERVAL '20 hours 31 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 34, 87, (CURRENT_DATE + INTERVAL '20 hours 4 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 5, 86, (CURRENT_DATE + INTERVAL '21 hours 24 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 39, 83, (CURRENT_DATE + INTERVAL '21 hours 6 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (67, 1, 3, 13, 91, (CURRENT_DATE + INTERVAL '20 hours 27 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (68, 1, 1, 32, 81, (CURRENT_DATE + INTERVAL '21 hours 46 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (68, 1, 1, 4, 90, (CURRENT_DATE + INTERVAL '21 hours 42 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (68, 1, 1, 2, 82, (CURRENT_DATE + INTERVAL '20 hours 53 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (68, 1, 1, 4, 78, (CURRENT_DATE + INTERVAL '20 hours 47 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (68, 1, 1, 57, 86, (CURRENT_DATE + INTERVAL '21 hours 42 minutes')::TIMESTAMPTZ);

-- Today daytime play logs for owner venue
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (63, 1, 3, 32, 83, (CURRENT_DATE + INTERVAL '11 hours 55 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (63, 1, 3, 48, 87, (CURRENT_DATE + INTERVAL '10 hours 18 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (64, 1, 1, 28, 79, (CURRENT_DATE + INTERVAL '14 hours 36 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (64, 1, 1, 38, 84, (CURRENT_DATE + INTERVAL '14 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (64, 1, 1, 12, 90, (CURRENT_DATE + INTERVAL '15 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (65, 1, 2, 13, 82, (CURRENT_DATE + INTERVAL '17 hours 54 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (65, 1, 2, 41, 74, (CURRENT_DATE + INTERVAL '16 hours 38 minutes')::TIMESTAMPTZ);
INSERT INTO play_logs (reservation_id, karaoke_id, user_id, song_id, score, played_at)
  VALUES (65, 1, 2, 48, 84, (CURRENT_DATE + INTERVAL '16 hours 17 minutes')::TIMESTAMPTZ);
