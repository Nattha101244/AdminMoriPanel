-- MoriPanel: add the explicitly approved second Owner
-- Run this once in Supabase Dashboard -> SQL Editor.
-- The account must already exist in Auth and have a confirmed email.

do $$
declare
  v_user_id uuid;
begin
  select id
    into v_user_id
  from auth.users
  where lower(email) = lower('Natthamonlovefai@gmail.com')
    and email_confirmed_at is not null
  limit 1;

  if v_user_id is null then
    raise exception 'No confirmed Supabase Auth account found for Natthamonlovefai@gmail.com. Register and confirm this email first.';
  end if;

  insert into public.admin_users (user_id, role)
  values (v_user_id, 'owner')
  on conflict (user_id)
  do update set role = 'owner';

  raise notice 'Second Owner granted for Natthamonlovefai@gmail.com (user_id=%)', v_user_id;
end
$$;
