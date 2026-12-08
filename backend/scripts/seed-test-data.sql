BEGIN;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM app_user
        WHERE username = 'test-instructor'
          AND status = 'ACTIVE'
    ) THEN
        RAISE EXCEPTION 'Active test-instructor is missing. Start the local stack and enable Keycloak test-user sync first.';
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM app_user
        WHERE username = 'test-student'
          AND status = 'ACTIVE'
    ) THEN
        RAISE EXCEPTION 'Active test-student is missing. Start the local stack and enable Keycloak test-user sync first.';
    END IF;
END
$$;

CREATE TEMP TABLE seed_courses ON COMMIT DROP AS
SELECT instructor.id AS instructor_id,
       topic.topic,
       edition.edition,
       topic.topic || ' Essentials - Edition ' || LPAD(edition.edition::TEXT, 2, '0') AS course_name,
       NULL::BIGINT AS course_id,
       NULL::BIGINT AS quiz_id
FROM app_user instructor
CROSS JOIN UNNEST(ARRAY[
    'Java',
    'Spring Boot',
    'REST API Design',
    'Database Design',
    'PostgreSQL',
    'Web Security',
    'Cloud Computing',
    'Software Testing',
    'Data Structures',
    'Software Architecture'
]) WITH ORDINALITY AS topic(topic, topic_position)
CROSS JOIN GENERATE_SERIES(1, 4) AS edition(edition)
WHERE instructor.username = 'test-instructor';

INSERT INTO course (name, description, price, status, instructor_id, created_at, updated_at)
SELECT seed.course_name,
       'A practical introduction to ' || seed.topic || ' with guided lessons, examples, and exercises.',
       (seed.edition * 5.00)::NUMERIC(10, 2),
       'PUBLISHED',
       seed.instructor_id,
       CURRENT_TIMESTAMP,
       CURRENT_TIMESTAMP
FROM seed_courses seed
WHERE NOT EXISTS (
    SELECT 1
    FROM course existing
    WHERE existing.name = seed.course_name
      AND existing.instructor_id = seed.instructor_id
);

UPDATE seed_courses seed
SET course_id = course.id
FROM course
WHERE course.name = seed.course_name
  AND course.instructor_id = seed.instructor_id;

INSERT INTO lesson (course_id, title, description, content, position, duration)
SELECT seed.course_id,
       seed.topic || ' - Module ' || LPAD(module.position::TEXT, 2, '0'),
       'Key concepts, examples, and practice activities for ' || seed.topic || '.',
       'This module introduces ' || seed.topic || ' concepts through practical examples and guided exercises.',
       module.position,
       15 + (module.position * 5)
FROM seed_courses seed
CROSS JOIN GENERATE_SERIES(1, 6) AS module(position)
WHERE NOT EXISTS (
    SELECT 1
    FROM lesson existing
    WHERE existing.course_id = seed.course_id
      AND existing.position = module.position
);

INSERT INTO enrollment (student_id, course_id, status)
SELECT student.id, seed.course_id, 'ACTIVE'
FROM seed_courses seed
CROSS JOIN app_user student
WHERE student.username = 'test-student'
  AND NOT EXISTS (
      SELECT 1
      FROM enrollment existing
      WHERE existing.student_id = student.id
        AND existing.course_id = seed.course_id
  );

INSERT INTO lesson_progress (user_id, lesson_id, status, completed_at)
SELECT student.id,
       lesson.id,
       CASE
           WHEN lesson.position <= 2 THEN 'COMPLETED'
           WHEN lesson.position = 3 THEN 'IN_PROGRESS'
           ELSE 'NOT_STARTED'
       END,
       CASE WHEN lesson.position <= 2 THEN CURRENT_TIMESTAMP ELSE NULL END
FROM seed_courses seed
JOIN lesson ON lesson.course_id = seed.course_id
CROSS JOIN app_user student
WHERE student.username = 'test-student'
  AND NOT EXISTS (
      SELECT 1
      FROM lesson_progress existing
      WHERE existing.user_id = student.id
        AND existing.lesson_id = lesson.id
  );

INSERT INTO rating (user_id, course_id, rating, review)
SELECT student.id,
       seed.course_id,
       3 + (seed.edition % 3),
       CASE seed.edition % 4
           WHEN 0 THEN 'Clear explanations and useful hands-on examples.'
           WHEN 1 THEN 'A well-structured course with practical exercises.'
           WHEN 2 THEN 'The lessons are concise and easy to follow.'
           ELSE 'Helpful content with a good balance of theory and practice.'
       END
FROM seed_courses seed
CROSS JOIN app_user student
WHERE student.username = 'test-student'
  AND NOT EXISTS (
      SELECT 1
      FROM rating existing
      WHERE existing.user_id = student.id
        AND existing.course_id = seed.course_id
  );

INSERT INTO quiz (
    course_id,
    title,
    description,
    passing_score,
    max_attempts,
    time_limit_minutes,
    is_active
)
SELECT seed.course_id,
       seed.course_name || ' Knowledge Check',
       'A short knowledge check covering the key concepts in ' || seed.topic || '.',
       70,
       3,
       10,
       TRUE
FROM seed_courses seed
WHERE NOT EXISTS (
    SELECT 1
    FROM quiz existing
    WHERE existing.course_id = seed.course_id
      AND existing.title = seed.course_name || ' Knowledge Check'
);

UPDATE seed_courses seed
SET quiz_id = quiz.id
FROM quiz
WHERE quiz.course_id = seed.course_id
  AND quiz.title = seed.course_name || ' Knowledge Check';

INSERT INTO quiz_question (quiz_id, text, type, points, position)
SELECT seed.quiz_id,
       CASE question.position
           WHEN 1 THEN 'What is a key learning outcome for ' || seed.topic || '?'
           ELSE 'Which activity best supports learning ' || seed.topic || '?'
       END,
       'SINGLE_CHOICE',
       1,
       question.position
FROM seed_courses seed
CROSS JOIN GENERATE_SERIES(1, 2) AS question(position)
WHERE NOT EXISTS (
    SELECT 1
    FROM quiz_question existing
    WHERE existing.quiz_id = seed.quiz_id
      AND existing.position = question.position
);

INSERT INTO quiz_answer_option (question_id, text, is_correct, position)
SELECT question.id,
       answer.answer_text,
       answer.is_correct,
       answer.position
FROM quiz_question question
JOIN seed_courses seed ON seed.quiz_id = question.quiz_id
CROSS JOIN LATERAL (
    VALUES
        (
            1,
            'Understand core concepts and apply them to practical problems',
            TRUE
        ),
        (
            2,
            'Build and validate a small practical example',
            TRUE
        ),
        (
            3,
            'Skip practice and avoid working through examples',
            FALSE
        )
) AS answer(position, answer_text, is_correct)
WHERE NOT EXISTS (
    SELECT 1
    FROM quiz_answer_option existing
    WHERE existing.question_id = question.id
      AND existing.position = answer.position
);

COMMIT;
