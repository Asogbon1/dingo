-- Dingo: lets a signed-in user permanently delete their own account (Google Play requirement)
-- Run once in Supabase > SQL Editor.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $fn$
declare
  uid uuid := auth.uid();
begin
  if uid is null then
    raise exception 'Not signed in';
  end if;

  -- Keep order history for vendors, but remove the link to this person
  update public.orders set user_id = null where user_id = uid;
  update public.delivery_tracking set driver_id = null where driver_id = uid;

  -- Remove the user's own content and registrations
  delete from public.reviews where user_id = uid;
  delete from public.delivery_riders where user_id = uid or id = uid;
  delete from public.restaurants where user_id = uid or id = uid;
  delete from public.profiles where id = uid;

  -- Finally remove the login itself (identities/sessions cascade)
  delete from auth.users where id = uid;
end;
$fn$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
