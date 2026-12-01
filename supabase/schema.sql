-- 高一物理平台：云端同步表（单孩家庭，一行 JSONB 快照）
-- 在 Supabase Dashboard → SQL Editor 里整段粘贴执行一次即可。

create table if not exists public.physic_state (
  student_id text primary key,
  payload    jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);

alter table public.physic_state enable row level security;
grant select, insert, update on public.physic_state to authenticated;

-- 学生账号与家长账号都可读（家长端要看到孩子真实学情）
drop policy if exists ps_read on public.physic_state;
create policy ps_read on public.physic_state for select to authenticated
  using ((auth.jwt() ->> 'email') in ('student@example.com', 'parent@example.com'));

-- 只有学生能写，家长只读
drop policy if exists ps_ins on public.physic_state;
create policy ps_ins on public.physic_state for insert to authenticated
  with check ((auth.jwt() ->> 'email') = 'student@example.com');

drop policy if exists ps_upd on public.physic_state;
create policy ps_upd on public.physic_state for update to authenticated
  using ((auth.jwt() ->> 'email') = 'student@example.com')
  with check ((auth.jwt() ->> 'email') = 'student@example.com');
