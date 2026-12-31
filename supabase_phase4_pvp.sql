-- =====================================================================
-- POKÉPOTE v7 — PHASE 4 : COMBATS PVP 1V1 EN DIRECT (LOCKSTEP ATOMIQUE)
-- Exécuter une fois dans Supabase SQL Editor (100 % idempotent).
-- =====================================================================

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS pvp_wins        INT  NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS pvp_losses      INT  NOT NULL DEFAULT 0,
  ADD COLUMN IF NOT EXISTS pvp_packs_date  DATE NOT NULL DEFAULT (now() AT TIME ZONE 'utc')::date,
  ADD COLUMN IF NOT EXISTS pvp_packs_today INT  NOT NULL DEFAULT 0;

ALTER TABLE public.pvp_rooms
  ADD COLUMN IF NOT EXISTS host_deck_name  TEXT    NOT NULL DEFAULT 'Escouade de Prêt',
  ADD COLUMN IF NOT EXISTS guest_deck_name TEXT    NOT NULL DEFAULT 'Escouade de Prêt',
  ADD COLUMN IF NOT EXISTS host_recorded   BOOLEAN NOT NULL DEFAULT false,
  ADD COLUMN IF NOT EXISTS guest_recorded  BOOLEAN NOT NULL DEFAULT false;

CREATE INDEX IF NOT EXISTS pvp_rooms_status_idx ON public.pvp_rooms (status, created_at DESC);

CREATE TABLE IF NOT EXISTS public.pvp_moves (
  id         BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  room_code  TEXT        NOT NULL REFERENCES public.pvp_rooms(code) ON DELETE CASCADE,
  seq        INT         NOT NULL,
  actor_id   UUID        NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  payload    JSONB       NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE (room_code, seq)
);

CREATE INDEX IF NOT EXISTS pvp_moves_room_seq_idx ON public.pvp_moves (room_code, seq ASC);

ALTER TABLE public.pvp_moves ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "pvp_moves_read_participants" ON public.pvp_moves;
CREATE POLICY "pvp_moves_read_participants" ON public.pvp_moves
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.pvp_rooms r
       WHERE r.code = room_code
         AND (r.host_id = auth.uid() OR r.guest_id = auth.uid())
    )
  );

-- Mettre à jour _build_my_state pour exposer les stats & quota PvP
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

  IF v_prof.ai_packs_date <> v_today OR v_prof.pvp_packs_date <> v_today THEN
    UPDATE public.profiles
       SET ai_packs_date   = v_today,
           ai_packs_today  = CASE WHEN ai_packs_date = v_today THEN ai_packs_today ELSE 0 END,
           pvp_packs_date  = v_today,
           pvp_packs_today = CASE WHEN pvp_packs_date = v_today THEN pvp_packs_today ELSE 0 END,
           updated_at      = now()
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
    'pvp_pack_cap', 3,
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
      'pvpWins', v_prof.pvp_wins,
      'pvpLosses', v_prof.pvp_losses,
      'streak', v_prof.streak,
      'bestStreak', v_prof.best_streak,
      'bossWins', v_prof.boss_wins,
      'evolutionsDone', v_prof.evolutions_done,
      'weakHits', v_prof.weak_hits,
      'opened', v_prof.opened,
      'aiPacksToday', v_prof.ai_packs_today,
      'aiPacksDate', v_prof.ai_packs_date,
      'pvpPacksToday', v_prof.pvp_packs_today,
      'pvpPacksDate', v_prof.pvp_packs_date,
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

CREATE OR REPLACE FUNCTION public._verify_pvp_deck(
  p_uid        UUID,
  p_deck_id    TEXT,
  p_deck_cards JSONB
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_bad BOOLEAN := false;
BEGIN
  IF jsonb_typeof(p_deck_cards) <> 'array' OR jsonb_array_length(p_deck_cards) <> 12 THEN
    RAISE EXCEPTION 'Un deck PvP doit contenir exactement 12 cartes';
  END IF;

  IF p_deck_id = 'loaner-starter' THEN
    RETURN;
  END IF;

  SELECT EXISTS (
    SELECT 1
      FROM (
        SELECT elem AS card_id, count(*)::int AS need
          FROM jsonb_array_elements_text(p_deck_cards) AS elem
         GROUP BY elem
      ) req
      LEFT JOIN public.user_cards uc
        ON uc.user_id = p_uid AND uc.card_id = req.card_id
     WHERE req.need > COALESCE(uc.count, 0) OR req.need > 2
  ) INTO v_bad;

  IF v_bad THEN
    RAISE EXCEPTION 'Deck invalide : tu dois posséder toutes les cartes utilisées (max 2/carte)';
  END IF;
END;
$$;

CREATE OR REPLACE FUNCTION public._serialize_pvp_room(p_code TEXT)
RETURNS JSONB
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT jsonb_build_object(
    'code',          r.code,
    'status',        r.status,
    'seed',          r.seed,
    'hostId',        r.host_id,
    'hostUsername',  ph.username,
    'hostDeck',      r.host_deck,
    'hostDeckName',  r.host_deck_name,
    'guestId',       r.guest_id,
    'guestUsername', pg.username,
    'guestDeck',     r.guest_deck,
    'guestDeckName', r.guest_deck_name,
    'winnerId',      r.winner_id,
    'createdAt',     (extract(epoch FROM r.created_at) * 1000)::bigint,
    'updatedAt',     (extract(epoch FROM r.updated_at) * 1000)::bigint
  )
  FROM public.pvp_rooms r
  JOIN public.profiles ph ON ph.id = r.host_id
  LEFT JOIN public.profiles pg ON pg.id = r.guest_id
  WHERE r.code = p_code;
$$;

-- RPC 13 : LISTE DES SALONS OUVERTS DES AMIS
CREATE OR REPLACE FUNCTION public.rpc_pvp_list_rooms()
RETURNS JSONB
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT COALESCE(jsonb_agg(row_obj ORDER BY created_at DESC), '[]'::jsonb)
  FROM (
    SELECT r.created_at,
      jsonb_build_object(
        'code',         r.code,
        'status',       r.status,
        'hostId',       r.host_id,
        'hostUsername', ph.username,
        'hostDeckName', r.host_deck_name,
        'isMine',       (r.host_id = auth.uid()),
        'createdAt',    (extract(epoch FROM r.created_at) * 1000)::bigint
      ) AS row_obj
    FROM public.pvp_rooms r
    JOIN public.profiles ph ON ph.id = r.host_id
    WHERE r.status = 'waiting'
      AND r.created_at > now() - interval '2 hours'
    ORDER BY r.created_at DESC
    LIMIT 20
  ) t;
$$;

-- RPC 14 : CRÉER UN SALON 1V1 (CODE 4 CARACTÈRES + GRAINE RNG)
CREATE OR REPLACE FUNCTION public.rpc_pvp_create_room(
  p_deck_id    TEXT,
  p_deck_name  TEXT,
  p_deck_cards JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid   UUID := auth.uid();
  v_chars TEXT := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  v_code  TEXT;
  v_try   INT := 0;
  v_seed  BIGINT := floor(random() * 2147483646)::bigint + 1;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  PERFORM public._verify_pvp_deck(v_uid, p_deck_id, p_deck_cards);

  UPDATE public.pvp_rooms
     SET status = 'cancelled', updated_at = now()
   WHERE host_id = v_uid AND status = 'waiting';

  LOOP
    v_try := v_try + 1;
    v_code :=
      substr(v_chars, 1 + floor(random() * length(v_chars))::int, 1) ||
      substr(v_chars, 1 + floor(random() * length(v_chars))::int, 1) ||
      substr(v_chars, 1 + floor(random() * length(v_chars))::int, 1) ||
      substr(v_chars, 1 + floor(random() * length(v_chars))::int, 1);

    BEGIN
      INSERT INTO public.pvp_rooms (code, host_id, status, seed, host_deck, host_deck_name)
      VALUES (v_code, v_uid, 'waiting', v_seed, p_deck_cards, COALESCE(NULLIF(trim(p_deck_name), ''), 'Deck Perso'));
      EXIT;
    EXCEPTION WHEN unique_violation THEN
      IF v_try >= 25 THEN RAISE EXCEPTION 'Impossible de générer un code de salon'; END IF;
    END;
  END LOOP;

  RETURN public._serialize_pvp_room(v_code);
END;
$$;

-- RPC 15 : REJOINDRE UN SALON PAR CODE
CREATE OR REPLACE FUNCTION public.rpc_pvp_join_room(
  p_code       TEXT,
  p_deck_id    TEXT,
  p_deck_name  TEXT,
  p_deck_cards JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid  UUID := auth.uid();
  v_code TEXT := upper(trim(COALESCE(p_code, '')));
  v_room public.pvp_rooms%ROWTYPE;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  IF char_length(v_code) <> 4 THEN RAISE EXCEPTION 'Code salon invalide (4 caractères)'; END IF;
  PERFORM public._verify_pvp_deck(v_uid, p_deck_id, p_deck_cards);

  SELECT * INTO v_room FROM public.pvp_rooms WHERE code = v_code FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Salon % introuvable', v_code; END IF;
  IF v_room.status <> 'waiting' THEN RAISE EXCEPTION 'Ce salon n''est plus disponible'; END IF;
  IF v_room.host_id = v_uid THEN RAISE EXCEPTION 'Tu ne peux pas rejoindre ton propre salon'; END IF;

  UPDATE public.pvp_rooms
     SET guest_id        = v_uid,
         guest_deck      = p_deck_cards,
         guest_deck_name = COALESCE(NULLIF(trim(p_deck_name), ''), 'Deck Perso'),
         status          = 'active',
         updated_at      = now()
   WHERE code = v_code;

  RETURN public._serialize_pvp_room(v_code);
END;
$$;

-- RPC 16 : ANNULER UN SALON EN ATTENTE
CREATE OR REPLACE FUNCTION public.rpc_pvp_cancel_room(p_code TEXT)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid  UUID := auth.uid();
  v_code TEXT := upper(trim(COALESCE(p_code, '')));
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  UPDATE public.pvp_rooms
     SET status = 'cancelled', updated_at = now()
   WHERE code = v_code AND host_id = v_uid AND status = 'waiting';
  RETURN jsonb_build_object('ok', true);
END;
$$;

-- RPC 17 : ENVOYER UN COUP ATOMIQUE
CREATE OR REPLACE FUNCTION public.rpc_pvp_push_move(
  p_code    TEXT,
  p_payload JSONB
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid  UUID := auth.uid();
  v_code TEXT := upper(trim(COALESCE(p_code, '')));
  v_room public.pvp_rooms%ROWTYPE;
  v_seq  INT;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_room FROM public.pvp_rooms WHERE code = v_code FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Salon introuvable'; END IF;
  IF v_room.host_id <> v_uid AND v_room.guest_id <> v_uid THEN
    RAISE EXCEPTION 'Accès refusé à ce salon';
  END IF;
  IF v_room.status <> 'active' THEN
    RAISE EXCEPTION 'Le duel n''est plus actif';
  END IF;

  SELECT COALESCE(MAX(seq), 0) + 1 INTO v_seq
    FROM public.pvp_moves
   WHERE room_code = v_code;

  INSERT INTO public.pvp_moves (room_code, seq, actor_id, payload)
  VALUES (v_code, v_seq, v_uid, p_payload);

  UPDATE public.pvp_rooms SET updated_at = now() WHERE code = v_code;

  RETURN jsonb_build_object('seq', v_seq);
END;
$$;

-- RPC 18 : SYNCHRONISER L'ÉTAT DU SALON + NOUVEAUX COUPS (seq > p_after_seq)
CREATE OR REPLACE FUNCTION public.rpc_pvp_poll_room(
  p_code      TEXT,
  p_after_seq INT DEFAULT 0
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid   UUID := auth.uid();
  v_code  TEXT := upper(trim(COALESCE(p_code, '')));
  v_room  public.pvp_rooms%ROWTYPE;
  v_moves JSONB;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  SELECT * INTO v_room FROM public.pvp_rooms WHERE code = v_code;
  IF NOT FOUND THEN RAISE EXCEPTION 'Salon introuvable'; END IF;
  IF v_room.host_id <> v_uid AND v_room.guest_id <> v_uid THEN
    RAISE EXCEPTION 'Accès refusé à ce salon';
  END IF;

  SELECT COALESCE(jsonb_agg(
    jsonb_build_object(
      'seq',       m.seq,
      'actorId',   m.actor_id,
      'payload',   m.payload,
      'createdAt', (extract(epoch FROM m.created_at) * 1000)::bigint
    ) ORDER BY m.seq ASC
  ), '[]'::jsonb)
    INTO v_moves
    FROM public.pvp_moves m
   WHERE m.room_code = v_code AND m.seq > COALESCE(p_after_seq, 0);

  RETURN jsonb_build_object(
    'room',  public._serialize_pvp_room(v_code),
    'moves', v_moves
  );
END;
$$;

-- RPC 19 : CLÔTURER UN DUEL PVP ET CRÉDITER LES RÉCOMPENSES (IDEMPOTENT)
CREATE OR REPLACE FUNCTION public.rpc_pvp_finish_room(
  p_code    TEXT,
  p_outcome TEXT,
  p_my_pts  INT,
  p_opp_pts INT,
  p_turns   INT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_uid          UUID := auth.uid();
  v_code         TEXT := upper(trim(COALESCE(p_code, '')));
  v_room         public.pvp_rooms%ROWTYPE;
  v_prof         public.profiles%ROWTYPE;
  v_today        DATE := (now() AT TIME ZONE 'utc')::date;
  v_is_host      BOOLEAN;
  v_already      BOOLEAN;
  v_opp_id       UUID;
  v_opp_name     TEXT;
  v_my_deck_name TEXT;
  v_pack_granted BOOLEAN := false;
  v_pvp_today    INT := 0;
  v_pts_gain     INT := 5;
  v_xp_gain      INT := 15;
  v_winner       UUID := NULL;
BEGIN
  IF v_uid IS NULL THEN RAISE EXCEPTION 'Non connecté'; END IF;
  IF p_outcome NOT IN ('win','lose','draw') THEN RAISE EXCEPTION 'Issue invalide'; END IF;

  SELECT * INTO v_room FROM public.pvp_rooms WHERE code = v_code FOR UPDATE;
  IF NOT FOUND THEN RAISE EXCEPTION 'Salon introuvable'; END IF;
  IF v_room.host_id <> v_uid AND v_room.guest_id <> v_uid THEN
    RAISE EXCEPTION 'Accès refusé';
  END IF;

  v_is_host := (v_room.host_id = v_uid);
  v_already := CASE WHEN v_is_host THEN v_room.host_recorded ELSE v_room.guest_recorded END;
  v_opp_id  := CASE WHEN v_is_host THEN v_room.guest_id ELSE v_room.host_id END;
  v_my_deck_name := CASE WHEN v_is_host THEN v_room.host_deck_name ELSE v_room.guest_deck_name END;
  SELECT COALESCE(username, 'Ami') INTO v_opp_name FROM public.profiles WHERE id = v_opp_id;

  IF v_already THEN
    SELECT pvp_packs_today INTO v_pvp_today FROM public.profiles WHERE id = v_uid;
    RETURN jsonb_build_object(
      'packGranted', false,
      'pvpPacksToday', COALESCE(v_pvp_today, 0),
      'state', public._build_my_state(v_uid)
    );
  END IF;

  SELECT * INTO v_prof FROM public.profiles WHERE id = v_uid FOR UPDATE;
  v_pvp_today := CASE WHEN v_prof.pvp_packs_date = v_today THEN v_prof.pvp_packs_today ELSE 0 END;

  IF p_outcome = 'win' THEN
    v_pts_gain := 15; v_xp_gain := 40;
    v_winner := v_uid;
    IF COALESCE(p_turns, 0) >= 2 AND v_pvp_today < 3 THEN
      v_pack_granted := true;
      v_pvp_today := v_pvp_today + 1;
    END IF;
    UPDATE public.profiles
       SET wins = wins + 1,
           pvp_wins = pvp_wins + 1,
           points = points + v_pts_gain,
           xp = xp + v_xp_gain,
           packs = packs + (CASE WHEN v_pack_granted THEN 1 ELSE 0 END),
           pvp_packs_date = v_today,
           pvp_packs_today = v_pvp_today,
           streak = streak + 1,
           best_streak = GREATEST(best_streak, streak + 1),
           updated_at = now()
     WHERE id = v_uid;
  ELSIF p_outcome = 'draw' THEN
    v_pts_gain := 10; v_xp_gain := 20;
    UPDATE public.profiles
       SET draws = draws + 1,
           points = points + v_pts_gain,
           xp = xp + v_xp_gain,
           updated_at = now()
     WHERE id = v_uid;
  ELSE
    v_winner := v_opp_id;
    UPDATE public.profiles
       SET losses = losses + 1,
           pvp_losses = pvp_losses + 1,
           points = points + v_pts_gain,
           xp = xp + v_xp_gain,
           streak = 0,
           updated_at = now()
     WHERE id = v_uid;
  END IF;

  UPDATE public.pvp_rooms
     SET status         = 'finished',
         winner_id      = COALESCE(winner_id, v_winner),
         host_recorded  = CASE WHEN v_is_host THEN true ELSE host_recorded END,
         guest_recorded = CASE WHEN NOT v_is_host THEN true ELSE guest_recorded END,
         updated_at     = now()
   WHERE code = v_code;

  INSERT INTO public.match_history (user_id, mode, outcome, ai_level, player_deck, opp_deck, p_pts, o_pts, turns)
  VALUES (v_uid, 'pvp', p_outcome, 'pvp', v_my_deck_name, v_opp_name, GREATEST(0, COALESCE(p_my_pts, 0)), GREATEST(0, COALESCE(p_opp_pts, 0)), GREATEST(1, COALESCE(p_turns, 1)));

  RETURN jsonb_build_object(
    'packGranted',   v_pack_granted,
    'pvpPacksToday', v_pvp_today,
    'state',         public._build_my_state(v_uid)
  );
END;
$$;

GRANT EXECUTE ON FUNCTION public.rpc_pvp_list_rooms() TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_create_room(TEXT, TEXT, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_join_room(TEXT, TEXT, TEXT, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_cancel_room(TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_push_move(TEXT, JSONB) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_poll_room(TEXT, INT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.rpc_pvp_finish_room(TEXT, TEXT, INT, INT, INT) TO authenticated;
