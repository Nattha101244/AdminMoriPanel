-- MoriPanel: move the second Owner role to the replacement Auth user.
-- Run in Supabase Dashboard -> SQL Editor.
-- The new Auth UUID and email are checked together before changing admin_users.

do $$
declare
  v_new_user_id uuid := '80b7d831-c44f-4204-a307-3b138ac5246a';
  v_old_user_id uuid := '35f9dee1-1f19-42aa-9130-784527c1c22c';
  v_email text;
  v_confirmed_at timestamptz;
begin
  select email, email_confirmed_at
    into v_email, v_confirmed_at
  from auth.users
  where id = v_new_user_id;

  if v_email is null
     or lower(v_email) <> lower('Natthamonlovefai@gmail.com')
     or v_confirmed_at is null then
    raise exception 'The replacement Auth user is missing, email does not match, or email is not confirmed. No Owner role was changed.';
  end if;

  -- Grant Owner to the verified replacement account.
  insert into public.admin_users (user_id, role)
  values (v_new_user_id, 'owner')
  on conflict (user_id)
  do update set role = 'owner';

  -- Remove only the old account's admin role row; do not delete its Auth account.
  delete from public.admin_users
  where user_id = v_old_user_id;

  raise notice 'Owner role moved to % (%)', v_email, v_new_user_id;
end
$$;
