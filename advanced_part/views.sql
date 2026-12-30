create view v_tests_by_subject as
select
    s.subject_name,
    t.test_name,
    count(t.test_id) over (partition by s.subject_id) as tests_in_subject
from subject as s
join test as t on t.subject_id = s.subject_id
order by s.subject_name;

create view v_student_prev_score as
select
    u.full_name,
    t.test_name,
    a.score,
    LAG(a.score) over (partition by u.user_id order by a.assignment_id) as prev_score
from attempt as a
join users as u on u.user_id = a.user_id
join test_assignment as ta on ta.assignment_id = a.assignment_id
join test as t on t.test_id = ta.test_id
order by u.user_id, a.assignment_id;

create view v_assignment_debtors as
select
    ta.assignment_id,
    t.test_name,
    u.user_id,
    u.full_name
from test_assignment as ta
join users as u on u.group_id = ta.group_id
join test as t on t.test_id = ta.test_id
where not exists (
    select 1
    from attempt as a
    where a.assignment_id = ta.assignment_id
    and a.user_id = u.user_id
);

create view v_groups_without_tests as
SELECT
   g.group_name,
   g.academic_year
from group_class as g
left join test_assignment as t on t.group_id = g.group_id
where t.assignment_id is NULL;

create view v_score_vs_test_avg as
select
    u.full_name,
    t.test_name,
    a.score,
    round(avg(a.score) over (partition by t.test_id),2) as avg_score
from attempt as a
join users as u on u.user_id = a.user_id
join test_assignment as ta on ta.assignment_id = a.assignment_id
join test as t on t.test_id = ta.test_id
order by u.user_id, t.test_id;
