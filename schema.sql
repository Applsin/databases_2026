DROP TABLE IF EXISTS Review     CASCADE;
DROP TABLE IF EXISTS Enrollment CASCADE;
DROP TABLE IF EXISTS Lesson     CASCADE;
DROP TABLE IF EXISTS Course     CASCADE;
DROP TABLE IF EXISTS "User"     CASCADE;

CREATE TABLE "User" (
    user_id    SERIAL PRIMARY KEY,
    email      VARCHAR(255) NOT NULL UNIQUE,
    full_name  VARCHAR(255) NOT NULL,
    role       VARCHAR(20)  NOT NULL CHECK (role IN ('student', 'teacher')),
    created_at TIMESTAMP    NOT NULL DEFAULT NOW()
);

CREATE TABLE Course (
    course_id   SERIAL PRIMARY KEY,
    title       VARCHAR(255)  NOT NULL,
    description TEXT,
    price       DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    teacher_id  INTEGER       NOT NULL REFERENCES "User"(user_id),
    created_at  TIMESTAMP     NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_course_teacher ON Course(teacher_id);

CREATE TABLE Lesson (
    lesson_id    SERIAL PRIMARY KEY,
    course_id    INTEGER      NOT NULL REFERENCES Course(course_id) ON DELETE CASCADE,
    title        VARCHAR(255) NOT NULL,
    order_num    INTEGER      NOT NULL CHECK (order_num > 0),
    duration_min INTEGER      CHECK (duration_min > 0),
    UNIQUE (course_id, order_num)
);
CREATE INDEX idx_lesson_course ON Lesson(course_id);

CREATE TABLE Enrollment (
    enrollment_id SERIAL PRIMARY KEY,
    user_id       INTEGER     NOT NULL REFERENCES "User"(user_id),
    course_id     INTEGER     NOT NULL REFERENCES Course(course_id),
    enrolled_at   TIMESTAMP   NOT NULL DEFAULT NOW(),
    status        VARCHAR(20) NOT NULL DEFAULT 'active'
                  CHECK (status IN ('active', 'completed', 'dropped')),
    UNIQUE (user_id, course_id)
);
CREATE INDEX idx_enrollment_user   ON Enrollment(user_id);
CREATE INDEX idx_enrollment_course ON Enrollment(course_id);

CREATE TABLE Review (
    review_id  SERIAL PRIMARY KEY,
    user_id    INTEGER   NOT NULL REFERENCES "User"(user_id),
    course_id  INTEGER   NOT NULL REFERENCES Course(course_id),
    rating     INTEGER   NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment    TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
CREATE INDEX idx_review_user   ON Review(user_id);
CREATE INDEX idx_review_course ON Review(course_id);