begin;
create table public.gj_villages (
  owner uuid primary key references auth.users(id) on delete cascade,
  title text not null,
  name_key text unique not null,
  snapshot jsonb not null,
  xp integer not null check (xp >= 0),
  rev integer not null default 1,
  updated timestamptz not null default now()
);
create index gj_scores on public.gj_villages(xp desc, name_key);
alter table public.gj_villages enable row level security;
revoke all on public.gj_villages from public, anon, authenticated;

create function public.gj_read() returns jsonb
language sql stable security definer set search_path = '' as $$
  select jsonb_build_object('save',snapshot,'rev',rev,'updated',updated)
  from public.gj_villages where owner=auth.uid()
$$;

create function public.gj_write(p_save jsonb,p_rev integer) returns jsonb
language plpgsql security definer set search_path = '' as $$
declare
  player uuid := auth.uid();
  label text := translate(btrim(regexp_replace(p_save->>'name',' +',' ','g')),'يك','یک');
  canon text := lower(translate(label,'۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩ _-‌','01234567890123456789'));
  score integer;
  answer jsonb;
begin
  if player is null then raise insufficient_privilege; end if;
  if label is null or length(label)>14 or length(canon)<2 or
    label !~ '^[a-zA-Z0-9۰-۹٠-٩اآأإءؤئبپتثجچحخدذرزژسشصضطظعغفقکگلمنوهیۀ _‌-]+$'
    then return '{"error":"invalid_name"}'; end if;
  if p_save->'version' is distinct from '12'::jsonb or p_save ? 'trialSequence'
    or octet_length(p_save::text)>524288
    or jsonb_typeof(p_save->'objects') is distinct from 'array'
    or jsonb_typeof(p_save->'land') is distinct from 'array'
    or jsonb_typeof(p_save->'bag') is distinct from 'object'
    or jsonb_typeof(p_save->'xp') is distinct from 'number'
    or p_save->>'xp' !~ '^[0-9]{1,9}$'
    then return '{"error":"invalid_save"}'; end if;
  score := (p_save->>'xp')::integer;
  p_save := jsonb_set(p_save,'{name}',to_jsonb(label));
  if p_rev=0 then
    insert into public.gj_villages(owner,title,name_key,snapshot,xp)
      values(player,label,canon,p_save,score) on conflict(owner) do nothing
      returning jsonb_build_object('rev',rev,'updated',updated,'name',title) into answer;
  else
    update public.gj_villages set title=label,name_key=canon,snapshot=p_save,xp=score,
      rev=rev+1,updated=now() where owner=player and rev=p_rev
      returning jsonb_build_object('rev',rev,'updated',updated,'name',title) into answer;
  end if;
  return coalesce(answer,'{"error":"conflict"}'::jsonb);
exception when unique_violation then return '{"error":"name_taken"}';
end $$;

create function public.gj_board() returns jsonb
language sql stable security definer set search_path = '' as $$
  with scores as (
    select title as name,xp,owner=auth.uid() as me,rank() over(order by xp desc) as pos
    from public.gj_villages order by xp desc,name_key limit 50
  )
  select jsonb_build_object('top',coalesce((select jsonb_agg(scores) from scores),'[]'),
    'rev',(select rev from public.gj_villages where owner=auth.uid()),
    'rank',(select 1+(select count(*) from public.gj_villages v where v.xp>mine.xp)
       from public.gj_villages mine where owner=auth.uid()))
$$;
revoke execute on function public.gj_read(),public.gj_write(jsonb,integer),public.gj_board() from public,anon;
grant execute on function public.gj_read(),public.gj_write(jsonb,integer),public.gj_board() to authenticated;
notify pgrst,'reload schema';
commit;
