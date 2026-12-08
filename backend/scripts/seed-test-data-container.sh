#!/bin/sh
set -eu

attempt=0
while [ "$attempt" -lt 120 ]; do
    if psql -v ON_ERROR_STOP=1 -Atqc "
        SELECT to_regclass('public.app_user') IS NOT NULL
           AND to_regclass('public.course') IS NOT NULL
           AND to_regclass('public.lesson') IS NOT NULL
           AND to_regclass('public.enrollment') IS NOT NULL
           AND to_regclass('public.lesson_progress') IS NOT NULL
           AND to_regclass('public.rating') IS NOT NULL
           AND to_regclass('public.quiz') IS NOT NULL
           AND to_regclass('public.quiz_question') IS NOT NULL
           AND to_regclass('public.quiz_answer_option') IS NOT NULL;
    " 2>/dev/null | grep -qx 't' \
        && psql -v ON_ERROR_STOP=1 -Atqc "
            SELECT 1
            FROM app_user instructor
            CROSS JOIN app_user student
            WHERE instructor.username = 'test-instructor'
              AND instructor.status = 'ACTIVE'
              AND student.username = 'test-student'
              AND student.status = 'ACTIVE';
        " 2>/dev/null | grep -qx '1'; then
        echo 'Applying local test data.'
        exec psql -v ON_ERROR_STOP=1 -f /seed/seed-test-data.sql
    fi

    attempt=$((attempt + 1))
    sleep 2
done

echo 'Timed out waiting for Flyway migrations and synchronized Keycloak test users.' >&2
exit 1
