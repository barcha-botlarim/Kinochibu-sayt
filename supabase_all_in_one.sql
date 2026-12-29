-- KinochiBu — HAMMASI BIRDA Supabase SQL (yangi baza uchun 1 marta RUN bosing)

-- KinochiBu uchun tayyor ma'lumotlar bazasi jadvali (Supabase / PostgreSQL)
-- Supabase -> SQL Editor ga hammasini ko'chirib tashlang va RUN bosing.

CREATE TABLE IF NOT EXISTS movies (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  orig TEXT DEFAULT '',
  type TEXT NOT NULL DEFAULT 'movie', -- 'movie' yoki 'series'
  category TEXT NOT NULL DEFAULT 'Tarjima kinolar',
  genres JSONB DEFAULT '[]'::jsonb,
  year INTEGER DEFAULT 2026,
  country TEXT DEFAULT 'O''zbekiston',
  duration TEXT DEFAULT '120 daqiqa',
  imdb TEXT DEFAULT '8.0',
  is_free BOOLEAN DEFAULT false,
  in_hero BOOLEAN DEFAULT false,
  hero_order INTEGER DEFAULT 99,
  hidden BOOLEAN DEFAULT false,
  poster TEXT DEFAULT '',
  banner TEXT DEFAULT '',
  description TEXT DEFAULT '',
  director JSONB DEFAULT '{}'::jsonb,
  cast_list JSONB DEFAULT '[]'::jsonb,
  likes INTEGER DEFAULT 0,
  dislikes INTEGER DEFAULT 0,
  rank INTEGER DEFAULT 99,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS episodes (
  id BIGSERIAL PRIMARY KEY,
  movie_id TEXT REFERENCES movies(id) ON DELETE CASCADE,
  season INTEGER NOT NULL DEFAULT 1,
  number INTEGER NOT NULL,
  title TEXT DEFAULT '',
  is_free BOOLEAN DEFAULT false,
  video_url TEXT DEFAULT '',
  created_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE (movie_id, season, number)
);

CREATE TABLE IF NOT EXISTS ads (
  key TEXT PRIMARY KEY,
  label TEXT NOT NULL,
  text TEXT DEFAULT '',
  cta TEXT DEFAULT 'Ko''rish',
  target_url TEXT DEFAULT '',
  active BOOLEAN DEFAULT false,
  updated_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS app_users (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  phone TEXT UNIQUE NOT NULL,
  telegram_id BIGINT,
  balance INTEGER DEFAULT 0,
  subscription_name TEXT DEFAULT '2 kunlik bonus',
  subscription_until TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS favorites (
  user_id TEXT REFERENCES app_users(id) ON DELETE CASCADE,
  movie_id TEXT REFERENCES movies(id) ON DELETE CASCADE,
  created_at TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (user_id, movie_id)
);

CREATE TABLE IF NOT EXISTS settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL
);

INSERT INTO settings (key, value) VALUES ('admin_pin', '7777777')
ON CONFLICT (key) DO NOTHING;

INSERT INTO ads (key, label, text, cta, active) VALUES
  ('home', 'Bosh sahifa banner', 'KinochiBu Premium — 1 oyga atigi 19 000 so''m!', 'Ulash', true),
  ('player', 'Pleyer usti banner', 'Telegram kanalimizga obuna bo''ling!', 'O''tish', true)
ON CONFLICT (key) DO NOTHING;

-- KinochiBu — Yangi funksiyalar uchun baza yangilanishi (bir marta RUN bosing)
ALTER TABLE movies ADD COLUMN IF NOT EXISTS views INTEGER DEFAULT 0;

CREATE TABLE IF NOT EXISTS payment_requests (
  id BIGSERIAL PRIMARY KEY,
  user_id TEXT NOT NULL,
  user_name TEXT NOT NULL DEFAULT '',
  user_phone TEXT DEFAULT '',
  amount INTEGER NOT NULL DEFAULT 0,
  receipt_image TEXT DEFAULT '',
  note TEXT DEFAULT '',
  status TEXT NOT NULL DEFAULT 'pending', -- pending | approved | rejected
  created_at TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS tv_channels (
  id BIGSERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  program TEXT DEFAULT 'Jonli efir',
  category TEXT DEFAULT 'Milliy',
  stream_url TEXT DEFAULT '',
  color TEXT DEFAULT '#e50914',
  active BOOLEAN DEFAULT true,
  created_at TIMESTAMPTZ DEFAULT now()
);

INSERT INTO settings (key, value) VALUES
  ('card_number', ''),
  ('card_holder', ''),
  ('admin_telegram', '@kinochibu_admin'),
  ('plan_std_price', '19000'),
  ('plan_prem_price', '49000'),
  ('hero_interval_sec', '5'),
  ('tv_enabled', 'true'),
  ('custom_categories', '[]')
ON CONFLICT (key) DO NOTHING;

ALTER TABLE payment_requests DISABLE ROW LEVEL SECURITY;
ALTER TABLE tv_channels DISABLE ROW LEVEL SECURITY;
GRANT ALL ON TABLE payment_requests, tv_channels TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;

-- KinochiBu: Telegram orqali kirish (Yangi.TV uslubida) sessiyalar jadvali
-- Ushbu faylni Supabase SQL Editor ga nusxalab, RUN tugmasini bosing.

CREATE TABLE IF NOT EXISTS public.login_sessions (
    id TEXT PRIMARY KEY,
    expected_phone TEXT NOT NULL,
    code TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending',
    tg_id BIGINT,
    tg_name TEXT,
    tg_phone TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_login_sessions_created_at
    ON public.login_sessions (created_at DESC);

ALTER TABLE public.login_sessions DISABLE ROW LEVEL SECURITY;

GRANT ALL ON TABLE public.login_sessions TO anon, authenticated, service_role;

-- KinochiBu — Ruxsat qoidalari (Supabase SQL Editor ga qo'ying va RUN bosing)
ALTER TABLE movies DISABLE ROW LEVEL SECURITY;
ALTER TABLE episodes DISABLE ROW LEVEL SECURITY;
ALTER TABLE ads DISABLE ROW LEVEL SECURITY;
ALTER TABLE app_users DISABLE ROW LEVEL SECURITY;
ALTER TABLE favorites DISABLE ROW LEVEL SECURITY;
ALTER TABLE settings DISABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO anon, authenticated;
GRANT ALL ON TABLE movies, episodes, ads, app_users, favorites, settings TO anon, authenticated;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO anon, authenticated;
