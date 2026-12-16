-- Aceita login só com o primeiro nome (antes exigia nome e sobrenome).
-- Única mudança na função bingo_enter: a regex da chave passa de "+$" para "*$".
CREATE OR REPLACE FUNCTION public.bingo_enter(p_name text, p_key text, p_device text, p_card integer[], p_avatar text)
 RETURNS json
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_dev text; v_p bingo_players;
begin
  p_name := btrim(coalesce(p_name, ''));
  if coalesce(p_key, '') !~ '^[a-z0-9]+( [a-z0-9]+)*$' or length(p_key) > 40
     or length(p_name) not between 1 and 40
     or length(coalesce(p_device, '')) not between 8 and 64
     or p_card is null or cardinality(p_card) <> 25 or p_card[13] <> 0
     or exists (select 1 from unnest(p_card) c where c is null or c < 0 or c > 75) then
    raise exception 'invalid';
  end if;
  if p_avatar is null or p_avatar not in ('elefante','galinha','veado','macaco','boi') then p_avatar := 'galinha'; end if;
  select device_id into v_dev from bingo_player_devices where name_key = p_key;
  if found and v_dev <> p_device then
    return json_build_object('taken', true);
  end if;
  if not found then
    if exists (select 1 from bingo_players where name_key = p_key) then return json_build_object('taken', true); end if;
    if (select count(*) from bingo_players) >= 300 then raise exception 'full'; end if;
    insert into bingo_players (name, name_key, card, avatar) values (p_name, p_key, p_card, p_avatar);
    insert into bingo_player_devices (name_key, device_id) values (p_key, p_device);
  else
    update bingo_players
       set loads = loads + 1, card = coalesce(card, p_card), avatar = p_avatar, last_seen_at = now()
     where name_key = p_key;
  end if;
  select * into v_p from bingo_players where name_key = p_key;
  return json_build_object('taken', false, 'marked', v_p.marks || v_p.wrong,
    'line', v_p.bingo_at is not null, 'full', v_p.full_at is not null);
end $function$;
