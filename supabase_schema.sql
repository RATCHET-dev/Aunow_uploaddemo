-- Run this in Supabase: Project -> SQL Editor -> New query -> paste all -> Run

-- 1. Table to hold registered student emails
create table students (
  id uuid default gen_random_uuid() primary key,
  email text not null,
  domain text not null,
  domain_tag text not null check (domain_tag in ('aun','other')),
  school text not null check (school in ('Engineering','Arts & Sciences','Business','Law')),
  source text check (source in ('pasted_text','image_ocr','pdf_extract')),
  created_at timestamp with time zone default now()
);

-- 2. Turn on Row Level Security
alter table students enable row level security;

-- 3. Since dean login is handled in the app itself (not Supabase Auth),
--    allow the anon key to read/write — the app filters by school on its own.
--    (Fine for a demo. If you want real per-dean security later, add Supabase Auth
--    and swap these for auth.uid()-based policies.)
create policy "anon can read students"
  on students for select
  to anon
  using (true);

create policy "anon can insert students"
  on students for insert
  to anon
  with check (true);

create policy "anon can delete students"
  on students for delete
  to anon
  using (true);

-- 4. Enable Realtime on this table so all deans see updates live:
--    Go to Database -> Replication -> supabase_realtime -> toggle ON for "students"
--    (or run: alter publication supabase_realtime add table students;)
alter publication supabase_realtime add table students;
