-- =====================================================================
-- POKÉPOTE v7 — SCHÉMA SUPABASE COMPLET (COMPTES, COFFRE, ANTI-TRICHE)
-- Exécuter une seule fois dans : Supabase Dashboard -> SQL Editor -> Run
-- 100 % idempotent (peut être relancé sans perte de données).
-- =====================================================================

-- 1. CATALOGUE OFFICIEL DES 47 CARTES (39 PokéPotes + 8 Tactiques)
CREATE TABLE IF NOT EXISTS public.cards_catalog (
  id           TEXT PRIMARY KEY,
  name         TEXT NOT NULL,
  kind         TEXT NOT NULL CHECK (kind IN ('pokemon','item','supporter','stadium')),
  stage        INT  NOT NULL DEFAULT 0,
  evolves_from TEXT REFERENCES public.cards_catalog(id),
  rarity       TEXT NOT NULL CHECK (rarity IN ('common','uncommon','rare')),
  can_gold     BOOLEAN NOT NULL DEFAULT false,
  edition      TEXT NOT NULL DEFAULT 'all'
);

INSERT INTO public.cards_catalog (id, name, kind, stage, evolves_from, rarity, can_gold, edition) VALUES
  ('01-gratteo', 'Grattéo', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('04-benchuin', 'Benchuin', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('07-volanis', 'Volanis', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('10-prestidigeo', 'Prestidigeo', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('13-morgouche', 'Morgouche', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('16-julespliff', 'Julespliff', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('19-majidrague', 'Majidrague', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('22-flageobeuf', 'Flageobeuf', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('25-jeregourdin', 'Jérégourdin', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('28-chloedrame', 'Chloédrame', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('31-alexcasque', 'Alexcasque', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('34-axelmode', 'Axelmode', 'pokemon', 0, NULL, 'common', false, 'festival'),
  ('37-mamapetrin', 'Mamapétrin', 'pokemon', 0, NULL, 'common', false, 'night'),
  ('s07-odonnells', 'L''O''Donnell''s (Caen)', 'stadium', 0, NULL, 'uncommon', false, 'all'),
  ('s08-le32', 'Le 32', 'stadium', 0, NULL, 'uncommon', false, 'all'),
  ('t01-doliprane', 'Doliprane 1000', 'item', 0, NULL, 'uncommon', false, 'all'),
  ('t02-kebab', 'Kebab de 4h', 'item', 0, NULL, 'uncommon', false, 'all'),
  ('t03-uber', 'Uber de Retour', 'item', 0, NULL, 'common', false, 'all'),
  ('t04-tournee', 'Tournée Générale', 'supporter', 0, NULL, 'rare', false, 'all'),
  ('t05-videur', 'Videur du 32', 'supporter', 0, NULL, 'uncommon', false, 'all'),
  ('t06-after', 'After Improvisé', 'supporter', 0, NULL, 'common', false, 'all'),
  ('02-quaranteo', 'Quarantéo', 'pokemon', 1, '01-gratteo', 'uncommon', false, 'festival'),
  ('05-benouxor', 'Benouxor', 'pokemon', 1, '04-benchuin', 'uncommon', false, 'festival'),
  ('08-ricarnaque', 'Ricarnaque', 'pokemon', 1, '07-volanis', 'uncommon', false, 'night'),
  ('11-magi-bourre', 'Magi-Bourré', 'pokemon', 1, '10-prestidigeo', 'uncommon', false, 'night'),
  ('14-insou-morgan', 'Insou-Morgan', 'pokemon', 1, '13-morgouche', 'uncommon', false, 'festival'),
  ('17-pastisjules', 'Pastisjules', 'pokemon', 1, '16-julespliff', 'uncommon', false, 'festival'),
  ('20-charmajid', 'Charmajid', 'pokemon', 1, '19-majidrague', 'uncommon', false, 'night'),
  ('23-daubuff', 'Daubuff', 'pokemon', 1, '22-flageobeuf', 'uncommon', false, 'festival'),
  ('26-jereconda', 'Jéréconda', 'pokemon', 1, '25-jeregourdin', 'uncommon', false, 'night'),
  ('29-dramachloe', 'Dramachloé', 'pokemon', 1, '28-chloedrame', 'uncommon', false, 'night'),
  ('32-casquexandre', 'Casquexandre', 'pokemon', 1, '31-alexcasque', 'uncommon', false, 'night'),
  ('35-axeltempo', 'Axeltempo', 'pokemon', 1, '34-axelmode', 'uncommon', false, 'festival'),
  ('38-mamagalere', 'Mamagalère', 'pokemon', 1, '37-mamapetrin', 'uncommon', false, 'night'),
  ('03-patient-zero', 'Patient-Zéro', 'pokemon', 2, '02-quaranteo', 'rare', true, 'festival'),
  ('06-chui-titan', 'Chui-Titan', 'pokemon', 2, '05-benouxor', 'rare', true, 'festival'),
  ('09-pastisscroc', 'Pastisscroc', 'pokemon', 2, '08-ricarnaque', 'rare', true, 'night'),
  ('12-ko-cadabra', 'K.-O. Cadabra', 'pokemon', 2, '11-magi-bourre', 'rare', true, 'night'),
  ('15-melanchoc', 'Mélanchoc', 'pokemon', 2, '14-insou-morgan', 'rare', true, 'festival'),
  ('18-uptemjules', 'Uptemjules', 'pokemon', 2, '17-pastisjules', 'rare', true, 'festival'),
  ('21-charomajid', 'Charomajid', 'pokemon', 2, '20-charmajid', 'rare', true, 'night'),
  ('24-uptembeuf', 'Uptembeuf', 'pokemon', 2, '23-daubuff', 'rare', true, 'festival'),
  ('27-jerecolosse', 'Jérécolosse', 'pokemon', 2, '26-jereconda', 'rare', true, 'night'),
  ('30-apocachloe', 'Apocachloé', 'pokemon', 2, '29-dramachloe', 'rare', true, 'night'),
  ('33-alexcasko', 'Alexcasko', 'pokemon', 2, '32-casquexandre', 'rare', true, 'night'),
  ('36-uptempaxelle', 'Uptempaxelle', 'pokemon', 2, '35-axeltempo', 'rare', true, 'festival'),
  ('39-mamalegende', 'Mamalégende', 'pokemon', 2, '38-mamagalere', 'rare', true, 'night')
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  kind = EXCLUDED.kind,
  stage = EXCLUDED.stage,
  evolves_from = EXCLUDED.evolves_from,
  rarity = EXCLUDED.rarity,
  can_gold = EXCLUDED.can_gold,
  edition = EXCLUDED.edition;

-- 2. PROFILS JOUEURS (1 COMPTE PAR AMI)
CREATE TABLE IF NOT EXISTS public.profiles (
  id                   UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  username             TEXT NOT NULL CHECK (char_length(trim(username)) BETWEEN 2 AND 18),
  packs                INT  NOT NULL DEFAULT 3 CHECK (packs >= 0),
  next_free_pack_at    TIMESTAMPTZ NOT NULL DEFAULT (now() + interval '4 hours'),
  points               INT  NOT NULL DEFAULT 25 CHECK (points >= 0),
  xp                   INT  NOT NULL DEFAULT 0 CHECK (xp >= 0),
  wins                 INT  NOT NULL DEFAULT 0 CHECK (wins >= 0),
  losses               INT  NOT NULL DEFAULT 0 CHECK (losses >= 0),
  draws                INT  NOT NULL DEFAULT 0 CHECK (draws >= 0),
  streak               INT  NOT NULL DEFAULT 0 CHECK (streak >= 0),
  best_streak          INT  NOT NULL DEFAULT 0 CHECK (best_streak >= 0),
  boss_wins            INT  NOT NULL DEFAULT 0 CHECK (boss_wins >= 0),
  evolutions_done      INT  NOT NULL DEFAULT 0 CHECK (evolutions_done >= 0),
  weak_hits            INT  NOT NULL DEFAULT 0 CHECK (weak_hits >= 0),
  opened               INT  NOT NULL DEFAULT 0 CHECK (opened >= 0),
  ai_packs_date        DATE NOT NULL DEFAULT (now() AT TIME ZONE 'utc')::date,
  ai_packs_today       INT  NOT NULL DEFAULT 0 CHECK (ai_packs_today >= 0),
  selected_deck        TEXT NOT NULL DEFAULT 'loaner-starter',
  custom_deck          JSONB NOT NULL DEFAULT '[]'::jsonb,
  coin_skin            TEXT NOT NULL DEFAULT 'gold',
  claimed_achievements JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at           TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at           TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE UNIQUE INDEX IF NOT EXISTS profiles_username_lower_uidx
  ON public.profiles (lower(username));

-- 3. INVENTAIRE DES CARTES PAR COMPTE (ZERO DUPLICATION)
CREATE TABLE IF NOT EXISTS public.user_cards (
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  card_id TEXT NOT NULL REFERENCES public.cards_catalog(id),
  count   INT  NOT NULL DEFAULT 0 CHECK (count >= 0),
  gold    INT  NOT NULL DEFAULT 0 CHECK (gold >= 0 AND gold <= count),
  PRIMARY KEY (user_id, card_id)
);

-- 4. HISTORIQUE DES DUELS
CREATE TABLE IF NOT EXISTS public.match_history (
  id          BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  user_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  mode        TEXT NOT NULL DEFAULT 'ai' CHECK (mode IN ('ai','pvp')),
  outcome     TEXT NOT NULL CHECK (outcome IN ('win','lose','draw')),
  ai_level    TEXT,
  player_deck TEXT NOT NULL,
  opp_deck    TEXT NOT NULL,
  p_pts       INT  NOT NULL DEFAULT 0,
  o_pts       INT  NOT NULL DEFAULT 0,
  turns       INT  NOT NULL DEFAULT 1,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS match_history_user_idx ON public.match_history (user_id, created_at DESC);

-- 5. PRÉPARATION PHASE 3 — ÉCHANGES ENTRE AMIS (RARETÉ ÉGALE)
CREATE TABLE IF NOT EXISTS public.trades (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  from_user     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  to_user       UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  offer_card_id TEXT NOT NULL REFERENCES public.cards_catalog(id),
  offer_gold    BOOLEAN NOT NULL DEFAULT false,
  want_card_id  TEXT NOT NULL REFERENCES public.cards_catalog(id),
  want_gold     BOOLEAN NOT NULL DEFAULT false,
  status        TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','accepted','declined','cancelled')),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at   TIMESTAMPTZ,
  CHECK (from_user <> to_user)
);
CREATE INDEX IF NOT EXISTS trades_users_idx ON public.trades (to_user, status, created_at DESC);

-- 6. PRÉPARATION PHASE 4 — SALONS PVP TEMPS RÉEL
CREATE TABLE IF NOT EXISTS public.pvp_rooms (
  code        TEXT PRIMARY KEY CHECK (char_length(code) = 4),
  host_id     UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  guest_id    UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  status      TEXT NOT NULL DEFAULT 'waiting' CHECK (status IN ('waiting','active','finished','cancelled')),
  seed        BIGINT NOT NULL DEFAULT floor(random() * 2147483647)::bigint,
  host_deck   JSONB NOT NULL DEFAULT '[]'::jsonb,
  guest_deck  JSONB NOT NULL DEFAULT '[]'::jsonb,
  winner_id   UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- =====================================================================
-- SÉCURITÉ RLS (ZERO-TRUST : LECTURE CONTRÔLÉE, ÉCRITURE VIA RPC UNIQUEMENT)
-- =====================================================================
ALTER TABLE public.cards_catalog ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.user_cards    ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.match_history ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.trades        ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.pvp_rooms     ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "catalog_read" ON public.cards_catalog;
CREATE POLICY "catalog_read" ON public.cards_catalog FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "profiles_read" ON public.profiles;
CREATE POLICY "profiles_read" ON public.profiles FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "user_cards_read" ON public.user_cards;
CREATE POLICY "user_cards_read" ON public.user_cards FOR SELECT TO authenticated USING (true);

DROP POLICY IF EXISTS "match_history_read_own" ON public.match_history;
CREATE POLICY "match_history_read_own" ON public.match_history FOR SELECT TO authenticated USING (auth.uid() = user_id);

DROP POLICY IF EXISTS "trades_read_participants" ON public.trades;
CREATE POLICY "trades_read_participants" ON public.trades FOR SELECT TO authenticated
  USING (auth.uid() = from_user OR auth.uid() = to_user);

DROP POLICY IF EXISTS "pvp_rooms_read_auth" ON public.pvp_rooms;
CREATE POLICY "pvp_rooms_read_auth" ON public.pvp_rooms FOR SELECT TO authenticated USING (true);

-- =====================================================================
-- FONCTIONS HELPER & TRIGGER CRÉATION DE COMPTE
-- =====================================================================
CREATE OR REPLACE FUNCTION public._build_my_state(p_uid UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_prof   public.profiles%ROWTYPE;
  v_owned  JSONB;
  v_hist   JSONB;
  v_today  DATE := (now() AT TIME ZONE 'utc')::date;
BEGIN
  SELECT * INTO v_prof FROM public.profiles WHERE id = p_uid;
  IF NOT FOUND THEN
    RETURN NULL;
  END IF;

  IF v_prof.ai_packs_date <> v_today THEN
    UPDATE public.profiles
       SET ai_packs_date = v_today, ai_packs_today = 0, updated_at = now()
     WHERE id = p_uid
     RETURNING * INTO v_prof;
  END IF;

  SELECT COALESCE(jsonb_object_agg(card_id, jsonb_build_object('count', count, 'gold', gold)), '{}'::jsonb)
    INTO v_owned
    FROM public.user_cards
   WHERE user_id = p_uid AND count > 0;

  SELECT COALESCE(jsonb_agg(row_obj ORDER BY created_at DESC), '[]'::jsonb)
    INTO v_hist
    FROM (
      SELECT created_at, jsonb_build_object(
        'at', (extract(epoch FROM created_at) * 1000)::bigint,
        'mode', mode,
        'outcome', outcome,
        'aiLevel', COALESCE(ai_level, 'tactique'),
        'playerDeck', player_deck,
        'oppDeck', opp_deck,
        'pPts', p_pts,
        'oPts', o_pts,
        'turns', turns
      ) AS row_obj
      FROM public.match_history
      WHERE user_id = p_uid
      ORDER BY created_at DESC
      LIMIT 20
    ) s;

  RETURN jsonb_build_object(
    'server_now', now(),
    'ai_pack_cap', 5,
    'profile', jsonb_build_object(
      'id', v_prof.id,
      'playerName', v_prof.username,
      'packs', v_prof.packs,
      'nextFreePackAt', (extract(epoch FROM v_prof.next_free_pack_at) * 1000)::bigint,
      'points', v_prof.points,
      'xp', v_prof.xp,
      'wins', v_prof.wins,
      'losses', v_prof.losses,
      'draws', v_prof.draws,
      'streak', v_prof.streak,
      'bestStreak', v_prof.best_streak,
      'bossWins', v_prof.boss_wins,
      'evolutionsDone', v_prof.evolutions_done,
      'weakHits', v_prof.weak_hits,
      'opened', v_prof.opened,
      'aiPacksToday', v_prof.ai_packs_today,
      'aiPacksDate', v_prof.ai_packs_date,
      'selectedDeck', v_prof.selected_deck,
      'customDeck', v_prof.custom_deck,
      'coinSkin', v_prof.coin_skin,
      'claimedAchievements', v_prof.claimed_achievements
    ),
    'owned', v_owned,
    'matchHistory', v_hist
  );
END;
$$;

CREATE OR REPLACE FUNCTION public._ensure_profile(p_uid UUID, p_username TEXT DEFAULT NULL)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_clean TEXT;
  v_try   TEXT;
  v_n     INT := 0;
BEGIN
  IF EXISTS (SELECT 1 FROM public.profiles WHERE id = p_uid) THEN
    RETURN;
  END IF;

  v_clean := left(regexp_replace(COALESCE(trim(p_username), ''), '[^a-zA-Z0-9À-ÿ _-]', '', 'g'), 16);
  IF char_length(v_clean) < 2 THEN
    v_clean := 'Dresseur';
  END IF;

  v_try := v_clean;
  WHILE EXISTS (SELECT 1 FROM public.profiles WHERE lower(username) = lower(v_try)) LOOP
    v_n := v_n + 1;
    v_try := left(v_clean, 13) || '#' || (100 + floor(random() * 899)::int)::text;
    EXIT WHEN v_n > 15;
  END LOOP;

  INSERT INTO public.profiles (id, username) VALUES (p_uid, v_try)
  ON CONFLICT (id) DO NOTHING;

  INSERT INTO public.user_cards (user_id, card_id, count, gold) VALUES
    (p_uid, '01-gratteo', 1, 0),
    (p_uid, '04-benchuin', 1, 0),
    (p_uid, 't01-doliprane', 1, 0)
  ON CONFLICT (user_id, card_id) DO NOTHING;
END;
$$;

CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM public._ensure_profile(NEW.id, NEW.raw_user_meta_data->>'username');
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- =====================================================================
-- RPC 1 : INITIALISER / RÉCUPÉRER MON ÉTAT SERVEUR
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_get_my_state(p_fallback_username TEXT DEFAULT NULL)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid UUID := auth.uid();
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  PERFORM public._ensure_profile(v_uid, p_fallback_username);
  RETURN public._build_my_state(v_uid);
END;
$$;

-- =====================================================================
-- RPC 2 : RÉCLAMER LE BOOSTER GRATUIT (HORLOGE SERVEUR 4H)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_claim_free_pack()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid  UUID := auth.uid();
  v_prof public.profiles%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Profil introuvable'; END IF;

  IF now() < v_prof.next_free_pack_at THEN
    RAISE EXCEPTION 'Booster gratuit pas encore disponible';
  END IF;

  UPDATE public.profiles
     SET packs = packs + 1,
         next_free_pack_at = now() + interval '4 hours',
         updated_at = now()
   WHERE id = v_uid;

  RETURN public._build_my_state(v_uid);
END;
$$;

-- =====================================================================
-- RPC 3 : OUVRIR UN BOOSTER (TIRAGE 100 % SERVEUR ATOMIQUE)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_open_booster(p_edition TEXT DEFAULT 'all')
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid     UUID := auth.uid();
  v_prof    public.profiles%ROWTYPE;
  v_ed      TEXT := CASE WHEN p_edition IN ('all','festival','night') THEN p_edition ELSE 'all' END;
  v_slot    INT;
  v_roll    DOUBLE PRECISION;
  v_rarity  TEXT;
  v_gold    BOOLEAN;
  v_card_id TEXT;
  v_prev_c  INT;
  v_pull    JSONB := '[]'::jsonb;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Profil introuvable'; END IF;
  IF v_prof.packs <= 0 THEN RAISE EXCEPTION 'Aucun booster disponible'; END IF;

  UPDATE public.profiles
     SET packs = packs - 1,
         opened = opened + 1,
         points = points + 10,
         xp = xp + 20,
         updated_at = now()
   WHERE id = v_uid;

  FOR v_slot IN 0..4 LOOP
    v_gold := false;
    v_roll := random();

    IF v_slot < 3 THEN
      v_rarity := CASE WHEN v_roll < 0.65 THEN 'common' ELSE 'uncommon' END;
    ELSIF v_slot = 3 THEN
      IF v_roll < 0.05 THEN v_gold := true; v_rarity := 'rare';
      ELSIF v_roll < 0.34 THEN v_rarity := 'rare';
      ELSE v_rarity := 'uncommon';
      END IF;
    ELSE
      IF v_roll < 0.10 THEN v_gold := true; v_rarity := 'rare';
      ELSIF v_roll < 0.58 THEN v_rarity := 'rare';
      ELSE v_rarity := 'uncommon';
      END IF;
    END IF;

    IF v_gold THEN
      SELECT id INTO v_card_id
        FROM public.cards_catalog
       WHERE can_gold = true
         AND (v_ed = 'all' OR edition = v_ed OR kind <> 'pokemon')
       ORDER BY random() LIMIT 1;
    ELSE
      SELECT id INTO v_card_id
        FROM public.cards_catalog
       WHERE rarity = v_rarity
         AND (v_ed = 'all' OR edition = v_ed OR kind <> 'pokemon')
       ORDER BY random() LIMIT 1;
    END IF;

    IF v_card_id IS NULL THEN
      SELECT id INTO v_card_id FROM public.cards_catalog ORDER BY random() LIMIT 1;
      v_gold := false;
    END IF;

    SELECT COALESCE(count, 0) INTO v_prev_c
      FROM public.user_cards
     WHERE user_id = v_uid AND card_id = v_card_id;

    INSERT INTO public.user_cards (user_id, card_id, count, gold)
    VALUES (v_uid, v_card_id, 1, CASE WHEN v_gold THEN 1 ELSE 0 END)
    ON CONFLICT (user_id, card_id) DO UPDATE
      SET count = public.user_cards.count + 1,
          gold  = public.user_cards.gold + (CASE WHEN v_gold THEN 1 ELSE 0 END);

    v_pull := v_pull || jsonb_build_object(
      'cardId', v_card_id,
      'gold', v_gold,
      'isNew', (COALESCE(v_prev_c, 0) = 0)
    );
  END LOOP;

  RETURN jsonb_build_object('pull', v_pull, 'state', public._build_my_state(v_uid));
END;
$$;

-- =====================================================================
-- RPC 4 : FORGER UNE CARTE / GOLD FOIL (POINTS VÉRIFIÉS SERVEUR)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_craft_card(p_card_id TEXT, p_gold BOOLEAN DEFAULT false)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid  UUID := auth.uid();
  v_prof public.profiles%ROWTYPE;
  v_card public.cards_catalog%ROWTYPE;
  v_cost INT;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_card FROM public.cards_catalog WHERE id = p_card_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Carte inconnue'; END IF;
  IF p_gold AND NOT v_card.can_gold THEN RAISE EXCEPTION 'Cette carte ne peut pas être forgée en Gold Foil'; END IF;

  v_cost := CASE
    WHEN p_gold THEN 180
    WHEN v_card.rarity = 'rare' THEN 80
    WHEN v_card.rarity = 'uncommon' THEN 45
    ELSE 20
  END;

  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Profil introuvable'; END IF;
  IF v_prof.points < v_cost THEN RAISE EXCEPTION 'Points Booster insuffisants'; END IF;

  UPDATE public.profiles
     SET points = points - v_cost, updated_at = now()
   WHERE id = v_uid;

  INSERT INTO public.user_cards (user_id, card_id, count, gold)
  VALUES (v_uid, p_card_id, 1, CASE WHEN p_gold THEN 1 ELSE 0 END)
  ON CONFLICT (user_id, card_id) DO UPDATE
    SET count = public.user_cards.count + 1,
        gold  = public.user_cards.gold + (CASE WHEN p_gold THEN 1 ELSE 0 END);

  RETURN public._build_my_state(v_uid);
END;
$$;

-- =====================================================================
-- RPC 5 : METTRE À JOUR PROFIL, PIÈCE 3D & DECK PERSO (POSSESSION VÉRIFIÉE)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_update_settings(
  p_username      TEXT DEFAULT NULL,
  p_coin_skin     TEXT DEFAULT NULL,
  p_selected_deck TEXT DEFAULT NULL,
  p_custom_deck   JSONB DEFAULT NULL
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid   UUID := auth.uid();
  v_clean TEXT;
  v_id    TEXT;
  v_cnt   INT;
  v_own   INT;
  v_bases INT := 0;
  v_card  public.cards_catalog%ROWTYPE;
  v_prev  public.cards_catalog%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;

  IF p_username IS NOT NULL THEN
    v_clean := trim(p_username);
    IF char_length(v_clean) < 2 OR char_length(v_clean) > 18 THEN
      RAISE EXCEPTION 'Le pseudo doit contenir entre 2 et 18 caractères';
    END IF;
    IF EXISTS (SELECT 1 FROM public.profiles WHERE lower(username) = lower(v_clean) AND id <> v_uid) THEN
      RAISE EXCEPTION 'Ce pseudo est déjà pris par un autre ami';
    END IF;
    UPDATE public.profiles SET username = v_clean, updated_at = now() WHERE id = v_uid;
  END IF;

  IF p_coin_skin IS NOT NULL AND p_coin_skin IN ('gold','le32','odonnells','uptempo') THEN
    UPDATE public.profiles SET coin_skin = p_coin_skin, updated_at = now() WHERE id = v_uid;
  END IF;

  IF p_selected_deck IS NOT NULL THEN
    UPDATE public.profiles SET selected_deck = p_selected_deck, updated_at = now() WHERE id = v_uid;
  END IF;

  IF p_custom_deck IS NOT NULL THEN
    IF jsonb_typeof(p_custom_deck) <> 'array' OR jsonb_array_length(p_custom_deck) <> 12 THEN
      RAISE EXCEPTION 'Le deck perso doit contenir exactement 12 cartes';
    END IF;

    FOR v_id, v_cnt IN
      SELECT elem, count(*)::int
        FROM jsonb_array_elements_text(p_custom_deck) AS elem
       GROUP BY elem
    LOOP
      SELECT * INTO v_card FROM public.cards_catalog WHERE id = v_id;
      IF NOT FOUND THEN RAISE EXCEPTION 'Carte inconnue dans le deck : %', v_id; END IF;
      IF v_cnt > 2 THEN RAISE EXCEPTION 'Maximum 2 exemplaires par carte'; END IF;

      SELECT COALESCE(count, 0) INTO v_own FROM public.user_cards WHERE user_id = v_uid AND card_id = v_id;
      IF v_cnt > COALESCE(v_own, 0) THEN
        RAISE EXCEPTION 'Carte non possédée en quantité suffisante : %', v_card.name;
      END IF;

      IF v_card.kind = 'pokemon' AND v_card.stage = 0 THEN
        v_bases := v_bases + v_cnt;
      ELSIF v_card.kind = 'pokemon' AND v_card.stage > 0 THEN
        IF v_card.evolves_from IS NULL OR NOT EXISTS (
          SELECT 1 FROM jsonb_array_elements_text(p_custom_deck) e WHERE e = v_card.evolves_from
        ) THEN
          RAISE EXCEPTION '% nécessite sa pré-évolution dans le deck', v_card.name;
        END IF;
        IF v_card.stage = 2 THEN
          SELECT * INTO v_prev FROM public.cards_catalog WHERE id = v_card.evolves_from;
          IF v_prev.evolves_from IS NULL OR NOT EXISTS (
            SELECT 1 FROM jsonb_array_elements_text(p_custom_deck) e WHERE e = v_prev.evolves_from
          ) THEN
            RAISE EXCEPTION '% nécessite aussi sa Base dans le deck', v_card.name;
          END IF;
        END IF;
      END IF;
    END LOOP;

    IF v_bases < 2 THEN RAISE EXCEPTION 'Le deck doit contenir au moins 2 PokéPotes de Base'; END IF;
    UPDATE public.profiles SET custom_deck = p_custom_deck, updated_at = now() WHERE id = v_uid;
  END IF;

  RETURN public._build_my_state(v_uid);
END;
$$;

-- =====================================================================
-- RPC 6 : ENREGISTRER UN DUEL VS IA (PLAFOND 5 BOOSTERS / JOUR UTC)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_record_ai_match(
  p_outcome     TEXT,
  p_ai_level    TEXT,
  p_player_deck TEXT,
  p_opp_deck    TEXT,
  p_p_pts       INT,
  p_o_pts       INT,
  p_turns       INT,
  p_evos        INT DEFAULT 0,
  p_weak_hits   INT DEFAULT 0
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid        UUID := auth.uid();
  v_prof       public.profiles%ROWTYPE;
  v_today      DATE := (now() AT TIME ZONE 'utc')::date;
  v_ai_today   INT;
  v_lvl        TEXT := CASE WHEN p_ai_level IN ('casual','tactique','boss') THEN p_ai_level ELSE 'tactique' END;
  v_pts        INT := 0;
  v_xp         INT := 0;
  v_pack_gain  INT := 0;
  v_evos       INT := GREATEST(0, LEAST(COALESCE(p_evos, 0), 6));
  v_weaks      INT := GREATEST(0, LEAST(COALESCE(p_weak_hits, 0), 12));
  v_new_streak INT;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  IF p_outcome NOT IN ('win','lose','draw') THEN RAISE EXCEPTION 'Résultat invalide'; END IF;

  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Profil introuvable'; END IF;

  v_ai_today := CASE WHEN v_prof.ai_packs_date = v_today THEN v_prof.ai_packs_today ELSE 0 END;

  IF p_outcome = 'win' THEN
    v_pts := CASE WHEN v_lvl = 'boss' THEN 20 ELSE 15 END;
    v_xp  := CASE WHEN v_lvl = 'boss' THEN 55 ELSE 40 END;
    v_new_streak := v_prof.streak + 1;
    IF v_ai_today < 5 THEN
      v_pack_gain := 1;
      v_ai_today := v_ai_today + 1;
    END IF;
  ELSIF p_outcome = 'draw' THEN
    v_pts := 10; v_xp := 20;
    v_new_streak := v_prof.streak;
  ELSE
    v_pts := 5; v_xp := 15;
    v_new_streak := 0;
  END IF;

  UPDATE public.profiles
     SET packs           = packs + v_pack_gain,
         points          = points + v_pts,
         xp              = xp + v_xp,
         wins            = wins + CASE WHEN p_outcome = 'win' THEN 1 ELSE 0 END,
         losses          = losses + CASE WHEN p_outcome = 'lose' THEN 1 ELSE 0 END,
         draws           = draws + CASE WHEN p_outcome = 'draw' THEN 1 ELSE 0 END,
         streak          = v_new_streak,
         best_streak     = GREATEST(best_streak, v_new_streak),
         boss_wins       = boss_wins + CASE WHEN p_outcome = 'win' AND v_lvl = 'boss' THEN 1 ELSE 0 END,
         evolutions_done = evolutions_done + v_evos,
         weak_hits       = weak_hits + v_weaks,
         ai_packs_date   = v_today,
         ai_packs_today  = v_ai_today,
         updated_at      = now()
   WHERE id = v_uid;

  INSERT INTO public.match_history (user_id, mode, outcome, ai_level, player_deck, opp_deck, p_pts, o_pts, turns)
  VALUES (
    v_uid, 'ai', p_outcome, v_lvl,
    left(COALESCE(p_player_deck, 'Deck'), 40),
    left(COALESCE(p_opp_deck, 'IA'), 40),
    GREATEST(0, LEAST(COALESCE(p_p_pts, 0), 5)),
    GREATEST(0, LEAST(COALESCE(p_o_pts, 0), 5)),
    GREATEST(1, LEAST(COALESCE(p_turns, 1), 99))
  );

  RETURN jsonb_build_object(
    'packGranted', (v_pack_gain = 1),
    'aiPacksToday', v_ai_today,
    'aiPackCap', 5,
    'ptsGain', v_pts,
    'xpGain', v_xp,
    'state', public._build_my_state(v_uid)
  );
END;
$$;

-- =====================================================================
-- RPC 7 : RÉCLAMER UN DÉFI (VÉRIFIÉ CÔTÉ SERVEUR)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_claim_achievement(p_ach_id TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid        UUID := auth.uid();
  v_prof       public.profiles%ROWTYPE;
  v_val        INT := 0;
  v_target     INT := 0;
  v_r_packs    INT := 0;
  v_r_pts      INT := 0;
  v_r_xp       INT := 0;
  v_uniq_pokes INT := 0;
  v_uniq_golds INT := 0;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Profil introuvable'; END IF;

  IF v_prof.claimed_achievements ? p_ach_id THEN
    RAISE EXCEPTION 'Défi déjà réclamé';
  END IF;

  SELECT count(*)::int INTO v_uniq_pokes
    FROM public.user_cards uc
    JOIN public.cards_catalog cc ON cc.id = uc.card_id
   WHERE uc.user_id = v_uid AND uc.count > 0 AND cc.kind = 'pokemon';

  SELECT count(*)::int INTO v_uniq_golds
    FROM public.user_cards uc
    JOIN public.cards_catalog cc ON cc.id = uc.card_id
   WHERE uc.user_id = v_uid AND uc.gold > 0 AND cc.kind = 'pokemon';

  CASE p_ach_id
    WHEN 'first-win'      THEN v_val := v_prof.wins;            v_target := 1;  v_r_packs := 1; v_r_pts := 20;  v_r_xp := 30;
    WHEN 'five-wins'      THEN v_val := v_prof.wins;            v_target := 5;  v_r_packs := 2; v_r_pts := 40;  v_r_xp := 60;
    WHEN 'boss-slayer'    THEN v_val := v_prof.boss_wins;       v_target := 1;  v_r_packs := 2; v_r_pts := 60;  v_r_xp := 80;
    WHEN 'hot-streak'     THEN v_val := GREATEST(v_prof.streak, v_prof.best_streak); v_target := 3; v_r_packs := 1; v_r_pts := 50; v_r_xp := 50;
    WHEN 'evo-master'     THEN v_val := v_prof.evolutions_done; v_target := 5;  v_r_packs := 1; v_r_pts := 30;  v_r_xp := 40;
    WHEN 'weak-striker'   THEN v_val := v_prof.weak_hits;       v_target := 5;  v_r_packs := 0; v_r_pts := 45;  v_r_xp := 40;
    WHEN 'dex-half'       THEN v_val := v_uniq_pokes;           v_target := 20; v_r_packs := 1; v_r_pts := 40;  v_r_xp := 50;
    WHEN 'dex-full'       THEN v_val := v_uniq_pokes;           v_target := 39; v_r_packs := 3; v_r_pts := 100; v_r_xp := 120;
    WHEN 'gold-hunter'    THEN v_val := v_uniq_golds;           v_target := 3;  v_r_packs := 2; v_r_pts := 80;  v_r_xp := 90;
    WHEN 'deck-architect' THEN v_val := CASE WHEN jsonb_typeof(v_prof.custom_deck) = 'array' AND jsonb_array_length(v_prof.custom_deck) = 12 THEN 1 ELSE 0 END;
                               v_target := 1; v_r_packs := 1; v_r_pts := 30; v_r_xp := 40;
    ELSE RAISE EXCEPTION 'Défi inconnu';
  END CASE;

  IF v_val < v_target THEN
    RAISE EXCEPTION 'Objectif du défi pas encore atteint';
  END IF;

  UPDATE public.profiles
     SET packs = packs + v_r_packs,
         points = points + v_r_pts,
         xp = xp + v_r_xp,
         claimed_achievements = claimed_achievements || jsonb_build_object(p_ach_id, (extract(epoch FROM now()) * 1000)::bigint),
         updated_at = now()
   WHERE id = v_uid;

  RETURN public._build_my_state(v_uid);
END;
$$;

-- =====================================================================
-- RPC 8 : CLASSEMENT DU GROUPE (AMIS)
-- =====================================================================
CREATE OR REPLACE FUNCTION public.rpc_get_leaderboard()
RETURNS JSONB
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(jsonb_agg(row_obj), '[]'::jsonb)
  FROM (
    SELECT jsonb_build_object(
      'id', p.id,
      'username', p.username,
      'xp', p.xp,
      'wins', p.wins,
      'losses', p.losses,
      'draws', p.draws,
      'bestStreak', p.best_streak,
      'opened', p.opened,
      'uniquePokes', COALESCE(c.uniq_pokes, 0),
      'goldCount', COALESCE(c.uniq_golds, 0)
    ) AS row_obj
    FROM public.profiles p
    LEFT JOIN (
      SELECT uc.user_id,
             count(*) FILTER (WHERE uc.count > 0 AND cc.kind = 'pokemon')::int AS uniq_pokes,
             count(*) FILTER (WHERE uc.gold > 0 AND cc.kind = 'pokemon')::int  AS uniq_golds
        FROM public.user_cards uc
        JOIN public.cards_catalog cc ON cc.id = uc.card_id
       GROUP BY uc.user_id
    ) c ON c.user_id = p.id
    ORDER BY COALESCE(c.uniq_pokes, 0) DESC, p.wins DESC, p.xp DESC
    LIMIT 40
  ) t;
$$;

GRANT EXECUTE ON FUNCTION public.rpc_get_my_state(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_claim_free_pack() TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_open_booster(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_craft_card(TEXT, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_update_settings(TEXT, TEXT, TEXT, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_record_ai_match(TEXT, TEXT, TEXT, TEXT, INT, INT, INT, INT, INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_claim_achievement(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_get_leaderboard() TO authenticated;

-- =====================================================================
-- POKÉPOTE v7 — PHASE 3 : ÉCHANGES 1-POUR-1 À RARETÉ ÉGALE (ATOMIQUES)
-- Peut être exécuté seul (si Phase 2 déjà installée) ou via supabase_schema.sql
-- =====================================================================

CREATE INDEX IF NOT EXISTS trades_from_user_idx ON public.trades (from_user, status, created_at DESC);

CREATE OR REPLACE FUNCTION public._check_user_has_copy(
  p_uid UUID,
  p_card_id TEXT,
  p_gold BOOLEAN
)
RETURNS BOOLEAN
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_cnt  INT := 0;
  v_gold INT := 0;
BEGIN
  SELECT COALESCE(count, 0), COALESCE(gold, 0)
    INTO v_cnt, v_gold
    FROM public.user_cards
   WHERE user_id = p_uid AND card_id = p_card_id;

  IF NOT FOUND THEN RETURN false; END IF;
  IF p_gold THEN
    RETURN v_gold >= 1 AND v_cnt >= 1;
  ELSE
    -- Exige au moins 1 exemplaire non-gold pour ne jamais violer CHECK (gold <= count)
    RETURN (v_cnt - v_gold) >= 1;
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public._transfer_card(
  p_from UUID,
  p_to UUID,
  p_card_id TEXT,
  p_gold BOOLEAN
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  UPDATE public.user_cards
     SET count = count - 1,
         gold  = gold - (CASE WHEN p_gold THEN 1 ELSE 0 END)
   WHERE user_id = p_from AND card_id = p_card_id;

  DELETE FROM public.user_cards
   WHERE user_id = p_from AND card_id = p_card_id AND count <= 0;

  INSERT INTO public.user_cards (user_id, card_id, count, gold)
  VALUES (p_to, p_card_id, 1, CASE WHEN p_gold THEN 1 ELSE 0 END)
  ON CONFLICT (user_id, card_id) DO UPDATE
    SET count = public.user_cards.count + 1,
        gold  = public.user_cards.gold + (CASE WHEN p_gold THEN 1 ELSE 0 END);
END;
$$;

CREATE OR REPLACE FUNCTION public._sanitize_deck_after_trade(p_uid UUID)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_deck JSONB;
  v_sel  TEXT;
  v_bad  BOOLEAN := false;
BEGIN
  SELECT custom_deck, selected_deck INTO v_deck, v_sel
    FROM public.profiles
   WHERE id = p_uid;

  IF v_sel <> 'custom' OR jsonb_typeof(v_deck) <> 'array' THEN
    RETURN;
  END IF;

  SELECT EXISTS (
    SELECT 1
      FROM (
        SELECT elem AS card_id, count(*)::int AS need
          FROM jsonb_array_elements_text(v_deck) AS elem
         GROUP BY elem
      ) req
      LEFT JOIN public.user_cards uc
        ON uc.user_id = p_uid AND uc.card_id = req.card_id
     WHERE req.need > COALESCE(uc.count, 0)
  ) INTO v_bad;

  IF v_bad THEN
    UPDATE public.profiles
       SET selected_deck = 'loaner-starter', updated_at = now()
     WHERE id = p_uid;
  END IF;
END;
$$;

-- RPC 9 : ANNUAIRE DES AMIS + LEURS INVENTAIRES POUR ÉCHANGE
CREATE OR REPLACE FUNCTION public.rpc_list_trade_directory()
RETURNS JSONB
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(jsonb_agg(row_obj ORDER BY lower(username) ASC), '[]'::jsonb)
  FROM (
    SELECT p.username,
      jsonb_build_object(
        'id', p.id,
        'username', p.username,
        'xp', p.xp,
        'wins', p.wins,
        'losses', p.losses,
        'uniquePokes', COALESCE((
          SELECT count(*)::int
            FROM public.user_cards uc
            JOIN public.cards_catalog cc ON cc.id = uc.card_id
           WHERE uc.user_id = p.id AND uc.count > 0 AND cc.kind = 'pokemon'
        ), 0),
        'goldCount', COALESCE((
          SELECT count(*)::int
            FROM public.user_cards uc
            JOIN public.cards_catalog cc ON cc.id = uc.card_id
           WHERE uc.user_id = p.id AND uc.gold > 0 AND cc.kind = 'pokemon'
        ), 0),
        'owned', COALESCE((
          SELECT jsonb_object_agg(uc.card_id, jsonb_build_object('count', uc.count, 'gold', uc.gold))
            FROM public.user_cards uc
           WHERE uc.user_id = p.id AND uc.count > 0
        ), '{}'::jsonb)
      ) AS row_obj
    FROM public.profiles p
    WHERE p.id <> auth.uid()
    LIMIT 40
  ) t;
$$;

-- RPC 10 : LISTE DE MES ÉCHANGES (REÇUS, ENVOYÉS, HISTORIQUE)
CREATE OR REPLACE FUNCTION public.rpc_get_my_trades()
RETURNS JSONB
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(jsonb_agg(row_obj ORDER BY created_at DESC), '[]'::jsonb)
  FROM (
    SELECT t.created_at,
      jsonb_build_object(
        'id', t.id,
        'fromUser', t.from_user,
        'fromUsername', pf.username,
        'toUser', t.to_user,
        'toUsername', pt.username,
        'offerCardId', t.offer_card_id,
        'offerGold', t.offer_gold,
        'wantCardId', t.want_card_id,
        'wantGold', t.want_gold,
        'status', t.status,
        'createdAt', (extract(epoch FROM t.created_at) * 1000)::bigint,
        'resolvedAt', CASE WHEN t.resolved_at IS NOT NULL THEN (extract(epoch FROM t.resolved_at) * 1000)::bigint ELSE NULL END
      ) AS row_obj
    FROM public.trades t
    JOIN public.profiles pf ON pf.id = t.from_user
    JOIN public.profiles pt ON pt.id = t.to_user
    WHERE t.from_user = auth.uid() OR t.to_user = auth.uid()
    ORDER BY t.created_at DESC
    LIMIT 40
  ) s;
$$;

-- RPC 11 : PROPOSER UN ÉCHANGE 1-POUR-1 À RARETÉ ÉGALE
CREATE OR REPLACE FUNCTION public.rpc_create_trade(
  p_to_user       UUID,
  p_offer_card_id TEXT,
  p_offer_gold    BOOLEAN,
  p_want_card_id  TEXT,
  p_want_gold     BOOLEAN
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid        UUID := auth.uid();
  v_offer_card public.cards_catalog%ROWTYPE;
  v_want_card  public.cards_catalog%ROWTYPE;
  v_pending_n  INT := 0;
  v_tid        UUID;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  IF p_to_user IS NULL OR p_to_user = v_uid THEN RAISE EXCEPTION 'Destinataire invalide'; END IF;
  IF NOT EXISTS (SELECT 1 FROM public.profiles WHERE id = p_to_user) THEN
    RAISE EXCEPTION 'Ami introuvable';
  END IF;
  IF p_offer_card_id = p_want_card_id THEN
    RAISE EXCEPTION 'Impossible d''échanger une carte contre elle-même';
  END IF;

  SELECT * INTO v_offer_card FROM public.cards_catalog WHERE id = p_offer_card_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Carte proposée inconnue'; END IF;
  SELECT * INTO v_want_card FROM public.cards_catalog WHERE id = p_want_card_id;
  IF NOT FOUND THEN RAISE EXCEPTION 'Carte demandée inconnue'; END IF;

  -- Règle stricte : rareté égale & Gold <-> Gold uniquement
  IF COALESCE(p_offer_gold, false) <> COALESCE(p_want_gold, false) THEN
    RAISE EXCEPTION 'Les cartes Gold Foil ne peuvent s''échanger qu''entre Gold Foil';
  END IF;
  IF COALESCE(p_offer_gold, false) THEN
    IF NOT v_offer_card.can_gold OR NOT v_want_card.can_gold THEN
      RAISE EXCEPTION 'Carte non éligible Gold Foil';
    END IF;
  ELSIF v_offer_card.rarity <> v_want_card.rarity THEN
    RAISE EXCEPTION 'Échange refusé : les deux cartes doivent avoir exactement la même rareté';
  END IF;

  SELECT count(*)::int INTO v_pending_n
    FROM public.trades
   WHERE from_user = v_uid AND status = 'pending';
  IF v_pending_n >= 10 THEN
    RAISE EXCEPTION 'Maximum 10 propositions en attente simultanées';
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.trades
     WHERE from_user = v_uid AND to_user = p_to_user
       AND offer_card_id = p_offer_card_id AND offer_gold = COALESCE(p_offer_gold, false)
       AND want_card_id = p_want_card_id AND want_gold = COALESCE(p_want_gold, false)
       AND status = 'pending'
  ) THEN
    RAISE EXCEPTION 'Une proposition identique est déjà en attente chez cet ami';
  END IF;

  IF NOT public._check_user_has_copy(v_uid, p_offer_card_id, COALESCE(p_offer_gold, false)) THEN
    RAISE EXCEPTION 'Tu ne possèdes pas cette version de la carte à proposer';
  END IF;
  IF NOT public._check_user_has_copy(p_to_user, p_want_card_id, COALESCE(p_want_gold, false)) THEN
    RAISE EXCEPTION 'Ton ami ne possède pas cette version de la carte demandée';
  END IF;

  INSERT INTO public.trades (from_user, to_user, offer_card_id, offer_gold, want_card_id, want_gold)
  VALUES (v_uid, p_to_user, p_offer_card_id, COALESCE(p_offer_gold, false), p_want_card_id, COALESCE(p_want_gold, false))
  RETURNING id INTO v_tid;

  RETURN jsonb_build_object(
    'tradeId', v_tid,
    'trades', public.rpc_get_my_trades()
  );
END;
$$;

-- RPC 12 : ACCEPTER / REFUSER / ANNULER UN ÉCHANGE (TRANSACTION ATOMIQUE ANTI-DEADLOCK)
CREATE OR REPLACE FUNCTION public.rpc_respond_trade(
  p_trade_id UUID,
  p_action   TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid        UUID := auth.uid();
  v_tr         public.trades%ROWTYPE;
  v_offer_card public.cards_catalog%ROWTYPE;
  v_want_card  public.cards_catalog%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  IF p_action NOT IN ('accept','decline','cancel') THEN RAISE EXCEPTION 'Action invalide'; END IF;

  SELECT * INTO v_tr FROM public.trades WHERE id = p_trade_id FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Échange introuvable'; END IF;
  IF v_tr.status <> 'pending' THEN RAISE EXCEPTION 'Cet échange a déjà été traité'; END IF;

  IF p_action = 'cancel' THEN
    IF v_tr.from_user <> v_uid THEN RAISE EXCEPTION 'Seul l''expéditeur peut annuler cette offre'; END IF;
    UPDATE public.trades SET status = 'cancelled', resolved_at = now() WHERE id = p_trade_id;
    RETURN jsonb_build_object('status', 'cancelled', 'state', public._build_my_state(v_uid), 'trades', public.rpc_get_my_trades());
  END IF;

  IF p_action = 'decline' THEN
    IF v_tr.to_user <> v_uid THEN RAISE EXCEPTION 'Seul le destinataire peut refuser cette offre'; END IF;
    UPDATE public.trades SET status = 'declined', resolved_at = now() WHERE id = p_trade_id;
    RETURN jsonb_build_object('status', 'declined', 'state', public._build_my_state(v_uid), 'trades', public.rpc_get_my_trades());
  END IF;

  -- Action = 'accept'
  IF v_tr.to_user <> v_uid THEN RAISE EXCEPTION 'Seul le destinataire peut accepter cet échange'; END IF;

  -- Verrouillage déterministe des 2 profils (ORDER BY id ASC) pour éviter tout deadlock
  PERFORM 1 FROM public.profiles
   WHERE id IN (v_tr.from_user, v_tr.to_user)
   ORDER BY id ASC
   FOR UPDATE;

  SELECT * INTO v_offer_card FROM public.cards_catalog WHERE id = v_tr.offer_card_id;
  SELECT * INTO v_want_card  FROM public.cards_catalog WHERE id = v_tr.want_card_id;
  IF v_tr.offer_gold <> v_tr.want_gold OR (NOT v_tr.offer_gold AND v_offer_card.rarity <> v_want_card.rarity) THEN
    RAISE EXCEPTION 'Raretés incompatibles';
  END IF;

  IF NOT public._check_user_has_copy(v_tr.from_user, v_tr.offer_card_id, v_tr.offer_gold) THEN
    RAISE EXCEPTION 'Ton ami ne possède plus la carte proposée (refuse l''offre)';
  END IF;
  IF NOT public._check_user_has_copy(v_tr.to_user, v_tr.want_card_id, v_tr.want_gold) THEN
    RAISE EXCEPTION 'Tu ne possèdes plus la carte demandée';
  END IF;

  -- Transfert atomique bi-directionnel
  PERFORM public._transfer_card(v_tr.from_user, v_tr.to_user, v_tr.offer_card_id, v_tr.offer_gold);
  PERFORM public._transfer_card(v_tr.to_user, v_tr.from_user, v_tr.want_card_id, v_tr.want_gold);

  -- Sécurité Deck Perso si un joueur vient de céder une carte utilisée dans son deck
  PERFORM public._sanitize_deck_after_trade(v_tr.from_user);
  PERFORM public._sanitize_deck_after_trade(v_tr.to_user);

  -- Petit bonus XP d'entraide (+10 XP chacun)
  UPDATE public.profiles
     SET xp = xp + 10, updated_at = now()
   WHERE id IN (v_tr.from_user, v_tr.to_user);

  UPDATE public.trades SET status = 'accepted', resolved_at = now() WHERE id = p_trade_id;

  RETURN jsonb_build_object(
    'status', 'accepted',
    'state', public._build_my_state(v_uid),
    'trades', public.rpc_get_my_trades()
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.rpc_list_trade_directory() TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_get_my_trades() TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_create_trade(UUID, TEXT, BOOLEAN, TEXT, BOOLEAN) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_respond_trade(UUID, TEXT) TO authenticated;
