import csv
import hashlib
import random
from datetime import date, datetime, timedelta
from pathlib import Path

random.seed(42)
OUT = Path(__file__).parent

def write(name, header, rows):
    with open(OUT / f"{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(header)
        w.writerows(rows)

TR = dict(
    zip(
        "абвгдежзийклмнопрстуфхцчшщъыьэюя",
        [
            "a","b","v","g","d","e","zh","z","i","y","k","l","m","n","o","p",
            "r","s","t","u","f","kh","ts","ch","sh","sch","","y","","e","yu","ya",
        ],
    )
)

def translit(s):
    return "".join(TR.get(c, c) for c in s.lower())

subjects = [
    "Математика", "Алгебра", "Геометрия", "Вероятность и статистика",
    "Физика", "Химия", "Биология", "География",
    "История", "Обществознание", "Литература", "Русский язык",
    "Английский язык", "Немецкий язык", "Французский язык",
    "Испанский язык", "Китайский язык", "Итальянский язык",
    "Информатика", "Музыка", "Изобразительное искусство",
    "Труд (технология)", "Физическая культура",
    "Основы безопасности и защиты Родины",
]
n_subj = len(subjects)
write("subject", ["subject_id", "subject_name"], [(i + 1, s) for i, s in enumerate(subjects)])

base_roles = [
    "Ученик", "Завуч", "Администратор", "Куратор", "Методист",
    "Директор", "Тьютор", "Наблюдатель", "Родитель", "Библиотекарь",
]
roles = base_roles + [f"Учитель: {s}" for s in subjects]
write("role", ["role_id", "role_name"], [(i + 1, r) for i, r in enumerate(roles)])

cities = ["Москва","Санкт-Петербург","Казань","Новосибирск","Екатеринбург","Самара","Нижний Новгород","Пермь","Омск","Воронеж"]
streets = ["Ленина","Мира","Советская","Школьная","Гагарина","Пушкина","Садовая","Центральная","Молодёжная","Луговая","Парковая","Заводская","Победы","Кирова","Новая"]

def inn10():
    d = [random.randint(1, 9)] + [random.randint(0, 9) for _ in range(8)]
    k = [2, 4, 10, 3, 5, 9, 4, 6, 8]
    c = sum(a * b for a, b in zip(d, k)) % 11 % 10
    return "".join(map(str, d + [c]))

orgs, used_inn, used_nums = [], set(), set()
kinds = ["Школа", "Лицей", "Гимназия"]
for i in range(1, 51):
    while True:
        kind, n = random.choice(kinds), random.randint(1, 99)
        if (kind, n) not in used_nums:
            used_nums.add((kind, n))
            break
    while True:
        inn = inn10()
        if inn not in used_inn:
            used_inn.add(inn)
            break
    addr = f"г. {random.choice(cities)}, ул. {random.choice(streets)}, д. {random.randint(1, 120)}"
    orgs.append((i, f"{kind} №{n}", inn, addr))
write("organization", ["organization_id", "name", "inn", "address"], orgs)

groups, used = [], set()
org_ids = list(range(1, 51)) + random.sample(range(1, 51), 10)
for gid, oid in enumerate(org_ids, 1):
    while True:
        name = f"{random.randint(5, 11)}{random.choice('АБВГ')}"
        if (oid, name) not in used:
            used.add((oid, name))
            break
    year = "2026/2027" if random.random() < 0.8 else "2025/2026"
    groups.append((gid, name, year, oid))
write("student_group", ["group_id", "group_name", "academic_year", "organization_id"], groups)
group_org = {g[0]: g[3] for g in groups}

sur = [("Иванов","Иванова"),("Петров","Петрова"),("Сидоров","Сидорова"),("Смирнов","Смирнова"),("Кузнецов","Кузнецова"),
("Попов","Попова"),("Васильев","Васильева"),("Соколов","Соколова"),("Михайлов","Михайлова"),("Новиков","Новикова"),
("Фёдоров","Фёдорова"),("Морозов","Морозова"),("Волков","Волкова"),("Алексеев","Алексеева"),("Лебедев","Лебедева"),
("Семёнов","Семёнова"),("Егоров","Егорова"),("Павлов","Павлова"),("Козлов","Козлова"),("Степанов","Степанова"),
("Николаев","Николаева"),("Орлов","Орлова"),("Андреев","Андреева"),("Макаров","Макарова"),("Никитин","Никитина"),
("Захаров","Захарова"),("Зайцев","Зайцева"),("Соловьёв","Соловьёва"),("Борисов","Борисова"),("Яковлев","Яковлева")]
male = ["Александр","Дмитрий","Максим","Иван","Артём","Михаил","Никита","Даниил","Егор","Андрей","Кирилл","Илья"]
female = ["Анна","Мария","Елена","Дарья","Алиса","Полина","Софья","Виктория","Екатерина","Ксения","Ольга","Анастасия"]
fathers = [("Александрович","Александровна"),("Сергеевич","Сергеевна"),("Иванович","Ивановна"),("Дмитриевич","Дмитриевна"),
("Андреевич","Андреевна"),("Михайлович","Михайловна"),("Николаевич","Николаевна"),("Владимирович","Владимировна")]

def person():
    s, p = random.randrange(len(sur)), random.randrange(len(fathers))
    if random.random() < 0.5:
        return sur[s][0], random.choice(male), fathers[p][0]
    return sur[s][1], random.choice(female), fathers[p][1]

staff_roles = [2, 3, 4, 5, 6] + random.sample(range(11, len(roles) + 1), 15)
role_of = [1] * 100 + staff_roles
random.shuffle(role_of)

group_ids = [g[0] for g in groups]
student_groups = group_ids + [random.choice(group_ids) for _ in range(100 - len(group_ids))]
random.shuffle(student_groups)

users, seen_names, si = [], set(), 0
for uid in range(1, 121):
    while True:
        s, n, p = person()
        if (s, n, p) not in seen_names:
            seen_names.add((s, n, p))
            break
    role = role_of[uid - 1]
    if role == 1:
        gid = student_groups[si]
        si += 1
        oid = group_org[gid]
    else:
        gid = ""
        oid = random.randint(1, 50)
    email = f"{translit(s)}.{translit(n)[0]}{uid}@edu-test.ru"
    pwd = hashlib.sha256(f"demo-password-{uid}".encode()).hexdigest()
    users.append((uid, oid, role, gid, f"{s} {n} {p}", email, pwd))
write("app_user", ["user_id", "organization_id", "role_id", "group_id", "full_name", "email", "password_hash"], users)

students_by_group = {}
for u in users:
    if u[2] == 1:
        students_by_group.setdefault(u[3], []).append(u[0])

kinds_t = ["входной тест","итоговая контрольная","тест по теме 1","тест по теме 2","промежуточный контроль","проверочная работа","зачётный тест"]
tests = []
for tid in range(1, 61):
    sid = tid if tid <= n_subj else random.randint(1, n_subj)
    tests.append((tid, sid, f"{subjects[sid - 1]}: {random.choice(kinds_t)} №{tid}"))
write("test", ["test_id", "subject_id", "test_name"], tests)

stems = [
    "Выберите верное утверждение",
    "Какой из вариантов ответа правильный",
    "Укажите корректное определение",
    "Что из перечисленного относится к теме",
    "Выберите правильный результат",
    "Какое из следующих утверждений ложно, а какое истинно — отметьте верное",
]
questions, options = [], []
qid = oid_ = 0
q_points = {}
for t in tests:
    for k in range(1, random.randint(3, 5) + 1):
        qid += 1
        pts = random.choice([1, 1, 2, 2, 3, 5])
        questions.append((qid, t[0], f"Вопрос {k}. {random.choice(stems)} (тест «{t[2]}»)", pts))
        q_points[qid] = (t[0], pts)
        correct = random.randrange(4)
        for j, letter in enumerate("ABCD"):
            oid_ += 1
            options.append((oid_, qid, f"Вариант {letter} к вопросу {qid}", "true" if j == correct else "false"))
write("question", ["question_id", "test_id", "question_text", "points"], questions)
write("answer_option", ["option_id", "question_id", "answer_text", "is_correct"], options)

test_questions = {}
for q, (t, p) in q_points.items():
    test_questions.setdefault(t, []).append(p)

assigns, pairs = [], set()
while len(assigns) < 80:
    t, g = random.randint(1, 60), random.choice(group_ids)
    if (t, g) in pairs:
        continue
    pairs.add((t, g))
    start = date(2026, 9, 1) + timedelta(days=random.randint(0, 90))
    assigns.append((len(assigns) + 1, t, g, start.isoformat(), (start + timedelta(days=random.randint(7, 30))).isoformat()))
write("test_assignment", ["assignment_id", "test_id", "group_id", "start_date", "end_date"], assigns)

skill = {u[0]: random.uniform(0.35, 0.95) for u in users}
attempts = []
for aid in range(1, 301):
    a = random.choice(assigns)
    student = random.choice(students_by_group[a[2]])
    s_date = datetime.fromisoformat(a[3]) + timedelta(days=random.randint(0, 6), hours=random.randint(8, 19), minutes=random.randint(0, 59))
    e_dt = s_date + timedelta(minutes=random.randint(10, 45))
    max_pts = sum(test_questions[a[1]])
    score = sum(p for p in test_questions[a[1]] if random.random() < skill[student])
    if score >= max_pts * 0.5:
        status = "Сдано"
        end = e_dt.strftime("%Y-%m-%d %H:%M:%S")
    elif random.random() < 0.5:
        status = "Не сдано"
        end = e_dt.strftime("%Y-%m-%d %H:%M:%S")
    else:
        status = "Не сдано"
        end = ""
        score = 0
    attempts.append((aid, a[0], student, s_date.strftime("%Y-%m-%d %H:%M:%S"), end, score, status))
write("attempt", ["attempt_id", "assignment_id", "user_id", "start_time", "end_time", "score", "status"], attempts)
print("ok")
