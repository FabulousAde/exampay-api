# Exam Practice API

[![CI](https://github.com/FabulousAde/exampay-api/actions/workflows/ci.yml/badge.svg)](https://github.com/FabulousAde/exampay-api/actions/workflows/ci.yml)

A Rails 8 JSON API for exam practice. Students sign up, start a practice session for an exam type and subject, answer questions, and get a running percentage score. It is a standalone port of the core concepts of an existing exam-practice application.

## Stack

- Ruby 3.3, Rails 8.1 (API mode)
- MySQL 8.4 (`mysql2`)
- Password hashing with `has_secure_password` (bcrypt)
- HMAC-signed JWT for authentication
- Minitest request tests, GitHub Actions CI (tests, RuboCop, Brakeman, bundler-audit)

## Setup

You need Ruby 3.3 (see `.ruby-version`) and a running MySQL server.

1. Create a MySQL user that can create databases:

   ```sql
   CREATE USER 'exampay'@'localhost' IDENTIFIED BY 'your-password';
   GRANT ALL PRIVILEGES ON *.* TO 'exampay'@'localhost';
   ```

2. Set the database credentials as environment variables:

   ```bash
   export DB_USERNAME=exampay
   export DB_PASSWORD=your-password
   # optional, defaults to 127.0.0.1
   export DB_HOST=127.0.0.1
   ```

3. Install, create the databases, seed sample data and start the server:

   ```bash
   bundle install
   bin/rails db:create db:migrate db:seed
   bin/rails server
   ```

Set `JWT_SECRET` before running in production. The seed data is a few made-up sample records.

## Running tests

```bash
bin/rails test
```

CI runs the same suite against MySQL on every push, plus `bin/rubocop`, `bin/brakeman` and `bin/bundler-audit`.

## Endpoints

| Method | Path | Auth | Description |
|---|---|---|---|
| POST | `/api/v1/signup` | No | Create a student account, returns a token |
| POST | `/api/v1/login` | No | Returns a token, or 401 for bad credentials |
| GET | `/api/v1/me` | Yes | The current user |
| GET | `/api/v1/exam_types` | No | Exam types with their subjects |
| GET | `/api/v1/subjects` | No | Subjects |
| GET | `/api/v1/questions` | No | Filter by `exam_type_id`, `subject_id`, `year`, `limit` |
| POST | `/api/v1/exam_sessions` | Yes | Start a practice session |
| GET | `/api/v1/exam_sessions/:id` | Yes | A session with its attempts |
| POST | `/api/v1/exam_sessions/:exam_session_id/attempts` | Yes | Answer a question |

Authenticated requests send `Authorization: Bearer <token>`.

## Examples

Sign up:

```bash
curl -X POST http://localhost:3000/api/v1/signup \
  -H "Content-Type: application/json" \
  -d '{"name":"Ada","email":"ada@example.com","password":"password123","password_confirmation":"password123"}'
```

```json
{"token":"<jwt>","user":{"id":1,"name":"Ada","email":"ada@example.com","role":"student"}}
```

Answer a question:

```bash
curl -X POST http://localhost:3000/api/v1/exam_sessions/1/attempts \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '{"question_id":1,"question_option_id":2}'
```

```json
{"id":1,"is_correct":true,"score":100}
```

## Design decisions

- **Authentication:** `has_secure_password` (bcrypt) for passwords, and a signed JWT so the API stays stateless. The signup endpoint always creates a `student`.
- **Scoring:** each attempt is marked correct or incorrect in a model callback from the chosen option's `correct` flag, so clients cannot send their own result. The session score is the percentage of answered questions that are correct, recalculated in the same database transaction as the attempt.
- **Score denominator:** the score is `correct / answered`, not `correct / total questions`. This suits a practice mode where a student answers as many questions as they like.
- **One attempt per question:** answering the same question again updates the existing attempt instead of adding a duplicate.
- **Ownership:** sessions are always looked up through the current user, so one user cannot read or answer into another user's session (the API returns 404).
- **Exam integrity:** a question from a different exam type than the session is rejected with 422.
- **Database:** foreign keys and a unique index on user emails enforce integrity at the database level, not only in models.