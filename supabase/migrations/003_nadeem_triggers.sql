-- NADEEM - Triggers & Helper Functions
-- أتمتة إنشاء الملف الشخصي والإعدادات عند التسجيل

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  v_username text;
  v_full_name text;
begin
  v_username := coalesce(
    nullif(lower(trim(new.raw_user_meta_data->>'username')), ''),
    'nadeem_' || substr(new.id::text, 1, 8)
  );
  while exists (
    select 1 from public.profiles where username = v_username
  ) loop
    v_username := 'nadeem_' || substr(new.id::text, 1, 8) || '_' ||
      floor(random() * 9000 + 1000)::int::text;
  end loop;
  v_full_name := coalesce(
    nullif(trim(new.raw_user_meta_data->>'full_name'), ''),
    'مستخدم نديم'
  );

  begin
    insert into public.profiles (id, username, full_name)
    values (new.id, v_username, v_full_name)
    on conflict (id) do nothing;
  exception when unique_violation then
    for attempt in 1..100 loop
      v_username := 'nadeem_' || substr(new.id::text, 1, 8) || '_' || attempt::text;
      begin
        insert into public.profiles (id, username, full_name)
        values (new.id, v_username, v_full_name)
        on conflict (id) do nothing;
        exit;
      exception when unique_violation then
        null;
      end;
    end loop;
  end;

  insert into public.user_private (user_id, email)
  values (new.id, coalesce(new.email, ''))
  on conflict (user_id) do nothing;

  insert into public.user_settings (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- تحديث updated_at تلقائياً
create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_profiles_updated_at on public.profiles;
create trigger trg_profiles_updated_at
  before update on public.profiles
  for each row execute function public.set_updated_at();

drop trigger if exists trg_posts_updated_at on public.posts;
create trigger trg_posts_updated_at
  before update on public.posts
  for each row execute function public.set_updated_at();

drop trigger if exists trg_user_settings_updated_at on public.user_settings;
create trigger trg_user_settings_updated_at
  before update on public.user_settings
  for each row execute function public.set_updated_at();
