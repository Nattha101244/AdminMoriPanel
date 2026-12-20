-- MoriPanel: grant Owner to the explicitly approved second account.
-- Run once in Supabase Dashboard -> SQL Editor.
-- The UUID and email are checked together to prevent granting the wrong account.

do $$
declare
  v_user_id uuid := '35f9dee1-1f19-42aa-9130-784527c1c22c';
  v_email text;
  v_confirmed_at timestamptz;
begin
  select email, email_confirmed_at
    into v_email, v_confirmed_at
  from auth.users
  where id = v_user_id;

  if v_email is null
     or lower(v_email) <> lower('Natthamonlovefai@gmail.com')
     or v_confirmed_at is null then
    raise exception 'The specified Auth user is missing, email does not match, or email is not confirmed.';
  end if;

  insert into public.admin_users (user_id, role)
  values (v_user_id, 'owner')
  on conflict (user_id)
  do update set role = 'owner';

  raise notice 'Owner role granted to % (%)', v_email, v_user_id;
end
$$;
