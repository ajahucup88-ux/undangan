-- Aplikasi undangan orang tua: pengaturan, jadwal acara, dan daftar tamu.
-- Tabel baru saja; tabel announcement / wishes milik aplikasi pemberitahuan tidak disentuh.

create table if not exists public.invitation_settings (
    id smallint primary key default 1 check (id = 1),
    title text not null default 'Undangan Pertunangan',
    person_one_name text not null default 'Nama Mempelai 1',
    person_one_parents text not null default '',
    person_two_name text not null default 'Nama Mempelai 2',
    person_two_parents text not null default '',
    opening_text text not null default 'Dengan segala kerendahan hati, kami mengundang Bapak/Ibu/Saudara/i untuk hadir pada acara pertunangan kami.',
    closing_text text not null default 'Merupakan kehormatan dan kebahagiaan bagi kami apabila Bapak/Ibu/Saudara/i berkenan hadir dan memberikan doa restu. Terima kasih.',
    cover_photo_path text,
    wa_template text not null default E'Kepada Yth. {nama}\n\nDengan hormat, kami mengundang Anda ke acara pertunangan kami. Detail undangan dapat dibuka di tautan berikut:\n{link}\n\nTerima kasih.',
    updated_at timestamptz not null default now()
);

create table if not exists public.invitation_events (
    id uuid primary key default gen_random_uuid(),
    title text not null check (char_length(btrim(title)) between 1 and 120),
    event_date date,
    time_text text not null default '',
    venue_name text not null default '',
    address text not null default '',
    maps_url text not null default '',
    notes text not null default '',
    sort_order int not null default 0,
    created_at timestamptz not null default now()
);

create table if not exists public.invitation_guests (
    id uuid primary key default gen_random_uuid(),
    name text not null check (char_length(btrim(name)) between 1 and 120),
    slug text not null unique
        check (slug ~ '^[a-z0-9]+(-[a-z0-9]+)*$'
               and char_length(slug) <= 80
               and slug not in ('admin', 'index', '404', 'assets', 'src', 'supabase', 'og')),
    phone text check (phone is null or phone ~ '^[0-9]{7,15}$'),
    sent_at timestamptz,
    created_at timestamptz not null default now()
);

drop trigger if exists invitation_settings_updated_at on public.invitation_settings;
create trigger invitation_settings_updated_at
    before update on public.invitation_settings
    for each row execute function public.set_updated_at();

alter table public.invitation_settings enable row level security;
alter table public.invitation_events enable row level security;
alter table public.invitation_guests enable row level security;

revoke all on public.invitation_settings, public.invitation_events, public.invitation_guests from anon;
grant select, insert, update, delete on public.invitation_settings, public.invitation_events, public.invitation_guests to authenticated;

drop policy if exists "Admins manage invitation settings" on public.invitation_settings;
create policy "Admins manage invitation settings" on public.invitation_settings
    for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Admins manage invitation events" on public.invitation_events;
create policy "Admins manage invitation events" on public.invitation_events
    for all to authenticated using (public.is_admin()) with check (public.is_admin());

drop policy if exists "Admins manage invitation guests" on public.invitation_guests;
create policy "Admins manage invitation guests" on public.invitation_guests
    for all to authenticated using (public.is_admin()) with check (public.is_admin());

insert into public.invitation_settings (id) values (1) on conflict (id) do nothing;

-- Satu-satunya jalan publik: cari undangan berdasarkan slug nama tamu.
-- Tanpa slug  -> undangan umum (tanpa "Kepada Yth.").
-- Slug salah  -> {"found": false}. Daftar tamu tidak pernah bisa dibaca langsung.
create or replace function public.get_invitation(p_slug text default null)
returns jsonb
language plpgsql
stable
security definer
set search_path = public
as $$
declare
    g public.invitation_guests;
    v_name text;
begin
    if p_slug is not null and btrim(p_slug) <> '' then
        select * into g from public.invitation_guests where slug = lower(btrim(p_slug));
        if not found then
            return jsonb_build_object('found', false);
        end if;
        v_name := g.name;
    end if;

    return jsonb_build_object(
        'found', true,
        'guest_name', v_name,
        'settings', (select to_jsonb(s) - 'id' - 'wa_template' - 'updated_at'
                       from public.invitation_settings s where s.id = 1),
        'events', coalesce(
            (select jsonb_agg(to_jsonb(e) - 'created_at' order by e.sort_order, e.event_date, e.created_at)
               from public.invitation_events e),
            '[]'::jsonb)
    );
end;
$$;

revoke all on function public.get_invitation(text) from public;
grant execute on function public.get_invitation(text) to anon, authenticated;
