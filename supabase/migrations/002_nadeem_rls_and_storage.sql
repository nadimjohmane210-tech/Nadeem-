-- NADEEM - Row level security and storage

alter table public.profiles enable row level security;
alter table public.posts enable row level security;
alter table public.user_private enable row level security;
alter table public.user_settings enable row level security;

drop policy if exists "profiles read" on public.profiles;
create policy "profiles read" on public.profiles
  for select using (true);

drop policy if exists "profiles update own" on public.profiles;
create policy "profiles update own" on public.profiles
  for update using (auth.uid() = id);

drop policy if exists "posts read" on public.posts;
create policy "posts read" on public.posts
  for select using (true);

drop policy if exists "posts insert own" on public.posts;
create policy "posts insert own" on public.posts
  for insert with check (auth.uid() = author_id);

drop policy if exists "posts update own" on public.posts;
create policy "posts update own" on public.posts
  for update using (auth.uid() = author_id);

drop policy if exists "posts delete own" on public.posts;
create policy "posts delete own" on public.posts
  for delete using (auth.uid() = author_id);

drop policy if exists "private read own" on public.user_private;
create policy "private read own" on public.user_private
  for select using (auth.uid() = user_id);

drop policy if exists "settings read own" on public.user_settings;
create policy "settings read own" on public.user_settings
  for select using (auth.uid() = user_id);

drop policy if exists "settings update own" on public.user_settings;
create policy "settings update own" on public.user_settings
  for update using (auth.uid() = user_id);

insert into storage.buckets (id, name, public)
values ('nadeem-media', 'nadeem-media', true)
on conflict (id) do update set public = excluded.public;

drop policy if exists "media public read" on storage.objects;
create policy "media public read" on storage.objects
  for select using (bucket_id = 'nadeem-media');

drop policy if exists "media insert own" on storage.objects;
create policy "media insert own" on storage.objects
  for insert with check (
    bucket_id = 'nadeem-media'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "media update own" on storage.objects;
create policy "media update own" on storage.objects
  for update using (
    bucket_id = 'nadeem-media'
    and auth.uid()::text = (storage.foldername(name))[1]
  );

drop policy if exists "media delete own" on storage.objects;
create policy "media delete own" on storage.objects
  for delete using (
    bucket_id = 'nadeem-media'
    and auth.uid()::text = (storage.foldername(name))[1]
  );
