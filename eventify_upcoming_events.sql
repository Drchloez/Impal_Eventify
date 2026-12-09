-- =====================================================================
-- Eventify - Data event mendatang di Bandung (Des 2026 - Jun 2027)
-- Dijalankan SETELAH eventify_database.sql.
--
-- Judul, tanggal, dan venue diambil dari pemberitaan / kalender event
-- publik (Disparbud Jabar, infokonser.id, bandsintown, jadwal Persib,
-- colorrunfestival.id) per 9 Desember 2026. Jam yang tidak diumumkan,
-- deskripsi, harga, dan kuota tiket adalah DATA CONTOH untuk demo.
-- Script aman dijalankan ulang (event dengan judul sama dilewati).
-- =====================================================================
USE `eventify_database`;

DROP TEMPORARY TABLE IF EXISTS tmp_events;
CREATE TEMPORARY TABLE tmp_events (
  title VARCHAR(255), description TEXT, date DATE, time VARCHAR(50),
  location VARCHAR(255), capacity INT, category VARCHAR(100), image_url VARCHAR(255)
);

INSERT INTO tmp_events VALUES
('KICKFEST Rediscover 2026',
 'Festival clothing lokal, musik, dan kreatif tahunan khas Bandung. Puluhan brand independen, panggung musik, dan area kuliner selama tiga hari (11-13 Desember).',
 '2026-12-11', '13:00', 'Kota Bandung', 5000, 'Music',
 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800'),
('AKA-FEST 2026',
 'Festival musik akhir tahun di Istana Plaza Bandung dengan deretan band dan musisi lokal.',
 '2026-12-20', '15:00', 'Istana Plaza, Bandung', 2000, 'Music',
 'https://images.unsplash.com/photo-1501386761578-eac5c94b800a?w=800'),
('Terestra: Symphony of Bumi Pertiwi',
 'Konser orkestra yang membawakan aransemen lagu-lagu nusantara dalam format simfoni.',
 '2027-01-23', '19:00', 'Gedung Achmad Sanusi UPI, Bandung', 1200, 'Music',
 'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?w=800'),
('Monster of Noise IIII',
 'Gelaran musik keras edisi keempat: hardcore, metal, dan punk dari band-band Bandung dan sekitarnya.',
 '2027-01-31', '11:00', 'Laswi Heritage, Bandung', 1500, 'Music',
 'https://images.unsplash.com/photo-1459749411175-04bf5292ceea?w=800'),
('Persib vs Borneo FC - Super League 2026/2027',
 'Laga kandang Persib Bandung di putaran kedua Super League 2026/2027.',
 '2027-02-03', '19:00', 'Stadion GBLA, Bandung', 30000, 'Sport',
 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800'),
('Persib vs Madura United - Super League 2026/2027',
 'Laga kandang Persib Bandung di putaran kedua Super League 2026/2027.',
 '2027-02-14', '20:30', 'Stadion GBLA, Bandung', 30000, 'Sport',
 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800'),
('Neverland Bandung 2027',
 'Festival musik dengan line-up musisi pop dan indie nasional.',
 '2027-03-21', '14:00', 'Kota Bandung', 4000, 'Music',
 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=800'),
('Euphoria Life Festival (Elfest) 2027',
 'Festival musik dua hari (17-18 April) dengan ragam genre dan area experience.',
 '2027-04-17', '13:00', 'Kota Bandung', 6000, 'Music',
 'https://images.unsplash.com/photo-1470229722913-7c0e2dbbafd3?w=800'),
('Persib vs Persija - Super League 2026/2027',
 'Duel klasik Persib Bandung melawan Persija Jakarta di Stadion GBLA.',
 '2027-04-24', '15:30', 'Stadion GBLA, Bandung', 30000, 'Sport',
 'https://images.unsplash.com/photo-1574629810360-7efbbe195018?w=800'),
('Bandung Color Run Festival 2027',
 'Fun run penuh warna untuk umum. Peserta mendapat race pack dan bisa ikut festival musik setelah lari.',
 '2027-05-30', '06:00', 'Laswi Heritage, Bandung', 3000, 'Sport',
 'https://images.unsplash.com/photo-1452626038306-9aae5e071dd3?w=800'),
('Tony Ann Live in Bandung',
 'Pertunjukan piano solo dari komposer dan pianis Tony Ann.',
 '2027-06-03', '19:00', 'Cornerstone Bandung', 800, 'Music',
 'https://images.unsplash.com/photo-1465847899084-d164df4dedc6?w=800');

INSERT INTO events (title, description, date, time, location, capacity, category, image_url, created_by)
SELECT t.title, t.description, t.date, t.time, t.location, t.capacity, t.category, t.image_url, 1
FROM tmp_events t
WHERE NOT EXISTS (SELECT 1 FROM events e WHERE e.title = t.title);

-- Jenis tiket (nama event, nama tiket, harga, kuota)
DROP TEMPORARY TABLE IF EXISTS tmp_tickets;
CREATE TEMPORARY TABLE tmp_tickets (title VARCHAR(255), type_name VARCHAR(100), price DECIMAL(12,2), quota INT);
INSERT INTO tmp_tickets VALUES
('KICKFEST Rediscover 2026', 'Daily Pass', 50000, 4000),
('KICKFEST Rediscover 2026', '3-Day Pass', 120000, 1000),
('AKA-FEST 2026', 'Presale', 75000, 1500),
('AKA-FEST 2026', 'Normal', 100000, 500),
('Terestra: Symphony of Bumi Pertiwi', 'Balkon', 100000, 600),
('Terestra: Symphony of Bumi Pertiwi', 'Tribun Utama', 175000, 500),
('Terestra: Symphony of Bumi Pertiwi', 'VIP', 300000, 100),
('Monster of Noise IIII', 'Regular', 99000, 1300),
('Monster of Noise IIII', 'On The Spot', 130000, 200),
('Persib vs Borneo FC - Super League 2026/2027', 'Tribun Timur/Barat', 75000, 25000),
('Persib vs Borneo FC - Super League 2026/2027', 'VIP', 250000, 5000),
('Persib vs Madura United - Super League 2026/2027', 'Tribun Timur/Barat', 75000, 25000),
('Persib vs Madura United - Super League 2026/2027', 'VIP', 250000, 5000),
('Neverland Bandung 2027', 'Presale', 125000, 3000),
('Neverland Bandung 2027', 'VIP', 300000, 1000),
('Euphoria Life Festival (Elfest) 2027', 'Daily Pass', 150000, 4500),
('Euphoria Life Festival (Elfest) 2027', '2-Day Pass', 275000, 1500),
('Persib vs Persija - Super League 2026/2027', 'Tribun Timur/Barat', 100000, 25000),
('Persib vs Persija - Super League 2026/2027', 'VIP', 350000, 5000),
('Bandung Color Run Festival 2027', 'Fun Run 5K', 150000, 3000),
('Tony Ann Live in Bandung', 'Regular', 450000, 600),
('Tony Ann Live in Bandung', 'Front Row', 850000, 200);

INSERT INTO ticket_types (event_id, type_name, price, quota)
SELECT e.id, t.type_name, t.price, t.quota
FROM tmp_tickets t
JOIN events e ON e.title = t.title
WHERE NOT EXISTS (SELECT 1 FROM ticket_types x WHERE x.event_id = e.id AND x.type_name = t.type_name);

DROP TEMPORARY TABLE tmp_events;
DROP TEMPORARY TABLE tmp_tickets;
