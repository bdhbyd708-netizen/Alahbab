-- هيكل قاعدة بيانات منصة «الأحباب – مجتمع على طريق الخير» لـ Supabase (PostgreSQL)
-- انسخ هذا الكود وضعه داخل SQL Editor في مشروعك على Supabase ثم اضغط Run.

create table if not exists profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  name text not null,
  email text unique not null,
  role text not null default 'member' check (role in ('admin', 'moderator', 'organizer', 'member')),
  status text not null default 'active' check (status in ('active', 'suspended')),
  bio text default '',
  phone text default '',
  show_contact boolean default false,
  joined_at date default current_date
);

create table if not exists join_requests (
  id bigserial primary key,
  name text not null,
  email text not null,
  invite_code text,
  note text,
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz default now()
);

create table if not exists posts (
  id bigserial primary key,
  author_id uuid references profiles(id) on delete cascade,
  post_type text not null,
  content text not null,
  image_url text,
  shares_count int default 0,
  created_at timestamptz default now()
);

create table if not exists post_likes (
  post_id bigint references posts(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  primary key (post_id, user_id)
);

create table if not exists post_blessings (
  id bigserial primary key,
  post_id bigint references posts(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  dua_text text not null,
  created_at timestamptz default now()
);

create table if not exists comments (
  id bigserial primary key,
  post_id bigint references posts(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  body text not null,
  created_at timestamptz default now()
);

create table if not exists events (
  id bigserial primary key,
  title text not null,
  event_type text not null,
  event_date date not null,
  event_time text not null,
  location text not null,
  description text,
  organizer_id uuid references profiles(id),
  created_at timestamptz default now()
);

create table if not exists event_rsvps (
  event_id bigint references events(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade,
  status text not null check (status in ('yes', 'no')),
  primary key (event_id, user_id)
);

create table if not exists library_items (
  id bigserial primary key,
  title text not null,
  scholar_name text not null,
  category text not null,
  item_type text not null,
  summary text,
  source_url text,
  duration text,
  created_at timestamptz default now()
);

create table if not exists projects (
  id bigserial primary key,
  title text not null,
  goal text not null,
  description text,
  owner_id uuid references profiles(id),
  start_date date,
  end_date date,
  last_update text,
  created_at timestamptz default now()
);

create table if not exists project_tasks (
  id bigserial primary key,
  project_id bigint references projects(id) on delete cascade,
  title text not null,
  assignee_id uuid references profiles(id),
  status text not null default 'todo' check (status in ('todo', 'in_progress', 'done'))
);

create table if not exists mosques (
  id bigserial primary key,
  name text not null,
  address text not null,
  map_url text,
  visit_schedule text,
  notes text,
  status text default 'مخطط لزيارته',
  created_at timestamptz default now()
);

create table if not exists charities (
  id bigserial primary key,
  title text not null,
  category text not null,
  goal text not null,
  managers text,
  campaign_date date,
  participants_count int default 0,
  status text default 'قيد التخطيط',
  report text,
  created_at timestamptz default now()
);

create table if not exists heart_words (
  id bigserial primary key,
  text text not null,
  tag text not null,
  author_name text default 'مختارات الأحباب',
  likes_count int default 0,
  created_at timestamptz default now()
);

create table if not exists notifications (
  id bigserial primary key,
  user_id uuid references profiles(id) on delete cascade,
  text text not null,
  target text default 'home',
  is_read boolean default false,
  created_at timestamptz default now()
);

create table if not exists reports (
  id bigserial primary key,
  post_id bigint references posts(id) on delete cascade,
  reporter_id uuid references profiles(id),
  reason text not null,
  status text default 'pending',
  created_at timestamptz default now()
);

-- تفعيل حماية Row Level Security (RLS) على الجداول الأساسية
alter table profiles enable row level security;
alter table posts enable row level security;
alter table comments enable row level security;
alter table events enable row level security;
alter table event_rsvps enable row level security;
alter table heart_words enable row level security;

-- سياسة أساسية: فقط الأعضاء المسجلين دخولهم يرون المحتوى الداخلي
create policy "Members read profiles" on profiles for select using (auth.role() = 'authenticated');
create policy "Members update own profile" on profiles for update using (auth.uid() = id);
create policy "Members read posts" on posts for select using (auth.role() = 'authenticated');
create policy "Members create posts" on posts for insert with check (auth.uid() = author_id);
create policy "Members read comments" on comments for select using (auth.role() = 'authenticated');
create policy "Members create comments" on comments for insert with check (auth.uid() = user_id);
create policy "Members read events" on events for select using (auth.role() = 'authenticated');
create policy "Members manage own rsvp" on event_rsvps for all using (auth.uid() = user_id);
create policy "Members read heart words" on heart_words for select using (auth.role() = 'authenticated');
create policy "Members add heart words" on heart_words for insert with check (auth.role() = 'authenticated');
