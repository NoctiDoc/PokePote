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
