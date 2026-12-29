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
