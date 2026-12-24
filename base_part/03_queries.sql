SET search_path TO school;

-- 1 ученики, набравшие не менее 4 баллов, с указанием названия теста
SELECT
    u.full_name,
    a.score,
    t.test_name
FROM users as u
JOIN attempt as a on a.user_id = u.user_id
JOIN test_assignment as t_a on t_a.assignment_id = a.assignment_id
JOIN test as t on t.test_id = t_a.test_id
where a.score >= 4;

-- 2 ученики, начавшие решать тест, но бросившие его

SELECT
    u.full_name,
    t.test_name,
    a.start_time,
    a.end_time
FROM users as u
JOIN attempt as a on a.user_id = u.user_id
JOIN test_assignment as t_a on t_a.assignment_id = a.assignment_id
JOIN test as t on t.test_id = t_a.test_id
where a.end_time is NULL;

-- 3 ученики и их попытки, завершённые быстрее 2 минут с баллом не ниже среднего по платформе

SELECT
    u.full_name,
    t.test_name,
    a.start_time,
    a.end_time,
    (a.end_time - a.start_time) as duration
FROM users as u
JOIN attempt as a on a.user_id = u.user_id
JOIN test_assignment as t_a on t_a.assignment_id = a.assignment_id
JOIN test as t on t.test_id = t_a.test_id
where a.end_time is not NULL
    and (a.end_time - a.start_time) < INTERVAL '2 minutes'
    and a.score >= (select avg(score) from attempt);

-- 4 сколько в каждой школе учеников, учителей и админов

SELECT
    o.organization_name,
    r.role_name,
    count(u.user_id) as count_all
from organization as o
join users as u on u.organization_id = o.organization_id
join user_role as r on r.role_id = u.role_id
group by o.organization_name,r.role_name;

-- 5 поиск классов, которым ещё ни разу не назначали тесты

SELECT
   g.group_name,
   g.academic_year
from group_class as g
left join test_assignment as t on t.group_id = g.group_id
where t.assignment_id is NULL;

-- 6 сломанные вопросы, у которых нет ни одного правильного варианта ответа

SELECT
    q.question_id,
    q.question_text
from question_bank as q
where not exists (
    select 1
    from answer_option as a
    where a.question_id = q.question_id
    and a.is_correct = TRUE
    );

-- 7 поиск организаций, в которых зарегистрировано больше 5 пользователей (отсеять пустые или тестовые школы и оставить только те организации где платформой реально пользуются)
SELECT
    o.organization_id,
    o.organization_name
from organization as o
where organization_id in (
    select
        organization_id
    from users
    group by organization_id
    having count(user_id) >5
);

-- 8 поиск вопросов с максимальным баллом за правильный ответ
select
    q.question_id,
    q.question_text,
    t.test_name,
    q.points
from question_bank as q
join test as t on t.test_id = q.test_id
where points = (
    select
        max(p.points)
    from question_bank as p
);

-- 9 ученики без попыток по тесту, назначенному их классу
select
    ta.assignment_id,
    t.test_name,
    u.user_id,
    u.full_name
from test_assignment as ta
join users as u on u.group_id = ta.group_id
join user_role as r on r.role_id = u.role_id and r.role_name = 'Ученик'
join test as t on t.test_id = ta.test_id
where not exists (
    select 1
    from attempt as a
    where a.assignment_id = ta.assignment_id
    and a.user_id = u.user_id
);

-- 10 ученики, которые хотя бы раз провалили тест (есть попытка со статусом "не сдано"), но при этом уже пересдали его на 'сдано'

select distinct
    u.user_id,
    u.full_name
from users as u
join attempt as a on a.user_id = u.user_id
join test_assignment as ta on ta.assignment_id = a.assignment_id
where a.status = 'Сдано' and exists (
    select 1
    from attempt as aa
    where u.user_id = aa.user_id
    and aa.assignment_id = ta.assignment_id
    and aa.status = 'Не сдано'
    and aa.start_time < a.start_time
);

-- 11 рейтинг попыток по баллам внутри каждого теста

select
    s.subject_name,
    t.test_name,
    u.full_name,
    a.score,
        dense_rank() over (partition by t.test_id order by a.score DESC) as place_in_test
from subject as s
join test as t on t.subject_id = s.subject_id
join test_assignment as ta on ta.test_id = t.test_id
join attempt as a on a.assignment_id = ta.assignment_id
join users as u on u.user_id = a.user_id;

-- 12 предыдущий балл ученика по порядку прохождения попыток (по времени старта)

select
    u.full_name,
    t.test_name,
    a.score,
    LAG(a.score) over (partition by u.user_id order by a.start_time) as prev_score
from attempt as a
join users as u on u.user_id = a.user_id
join test_assignment as ta on ta.assignment_id = a.assignment_id
join test as t on t.test_id = ta.test_id
order by u.user_id, a.start_time;

-- 13 балл ученика на фоне среднего балла по этому же тесту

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

-- 14 каждый тест и сколько всего тестов заведено по этому же предмету

select
    s.subject_name,
    t.test_name,
    count(t.test_id) over (partition by s.subject_id) as tests_in_subject
from subject as s
join test as t on t.subject_id = s.subject_id
order by s.subject_name;

-- 15 каждый класс и сколько всего классов открыто в этой же школе

select
    o.organization_name,
    g.group_name,
    count(group_id) over (partition by o.organization_id) as groups_in_org
from organization as o
join group_class as g on g.organization_id = o.organization_id
order by o.organization_name;
