# Gradebook

A grade-keeping web application for an instructor and their students, built with Ruby on Rails 8 for the CS403 *Engineering Advanced Web Applications* coursework.

* The **instructor** manages courses, assessment items (weights), students, registrations and grades.
* **Students** see their courses, their grades and the computed weighted overall grade.
* **Visitors** see the courses of the last five semesters, can filter them by semester and open grade statistics in a popup.
* A **JSON API** offers student transcripts, batch grade submission and student CRUD.

## Quick start

```bash
bundle install
bin/rails db:setup
bin/rails server     # http://localhost:3000
bin/rails test
```

Demo accounts (password `Password123`):

* Instructor: `elena.marku@gradebook.test`
* Student: `arben.hoxha@students.gradebook.test`

## Deployment

Deployed on Render with PostgreSQL using the `render.yaml` Blueprint (`bin/render-build.sh` is the build script).
