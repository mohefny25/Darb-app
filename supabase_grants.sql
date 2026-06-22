-- Grant schema usage
grant usage on schema public to anon, authenticated;

-- Grant table permissions to authenticated users
grant select, insert, update on public.users          to authenticated;
grant select, insert, update on public.riders         to authenticated;
grant select, insert, update on public.drivers        to authenticated;
grant select, insert, update on public.rides          to authenticated;
grant select, insert, update on public.ratings        to authenticated;
grant select, insert, update on public.payments       to authenticated;
grant select, insert, update on public.notifications  to authenticated;
grant select, insert, update on public.chat_messages  to authenticated;

-- Grant read-only to anon (public data only — safe with RLS)
grant select on public.users to anon;
