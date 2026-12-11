# Exam Practice Rails API

A standalone Rails API port of the core exam-practice concepts from an existing exam-practice application.

## Features

- User signup and login
- HMAC-signed JWT authentication
- Exam types and subjects
- Exam sessions
- Question retrieval
- Answer attempts and percentage scoring

## Setup

```powershell
bundle install
bin/rails db:prepare
bin/rails db:seed
bin/rails server
```

Set `JWT_SECRET` before running in production.

## Example endpoints

```text
POST /api/v1/signup
POST /api/v1/login
GET  /api/v1/me
GET  /api/v1/exam_types
GET  /api/v1/subjects
GET  /api/v1/questions?exam_type_id=1&subject_id=1&year=2024&limit=15
POST /api/v1/exam_sessions
POST /api/v1/exam_sessions/:exam_session_id/attempts
```

This repository does not contain client source code, database credentials, API keys, uploaded files, or client-specific data.
