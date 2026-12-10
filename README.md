# Peerloop

Peerloop is a small class-based peer-feedback application for the CUHK software engineering project. Instructors create rounds, students submit text and review assigned peers, and instructors release feedback to its authors.

- Application: https://software-engineering-website.onrender.com
- Repository: https://github.com/SafiyaRashid123/Software-engineering-website
- Deployed version: [`61e38ff63baf8a4ae858b164eb82cca13243073a`](https://github.com/SafiyaRashid123/Software-engineering-website/commit/61e38ff63baf8a4ae858b164eb82cca13243073a)
- CI for the deployed version: [passing GitHub Actions run](https://github.com/SafiyaRashid123/Software-engineering-website/actions/runs/48587191278)

## Stack

Ruby 3.3.8, Rails 7.1, SQLite locally, PostgreSQL in production, RSpec, Cucumber and GitHub Actions. Rails provides database migrations, server-side sessions and request testing; RSpec and Cucumber support unit and acceptance testing.

## Local setup

Install Ruby 3.3.8, Bundler and SQLite development libraries. From this directory:

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

Open `http://localhost:3000`. To reload demo data, run `bin/rails db:seed`. The seed creates two separate classes and the following demo accounts, each with password `DemoPass123!`:

| Class | Instructor | Students |
| --- | --- | --- |
| Software Engineering | instructor.alpha@example.com | alex.alpha@example.com, sam.alpha@example.com, jordan.alpha@example.com |
| Design Thinking | instructor.beta@example.com | alex.beta@example.com, sam.beta@example.com, jordan.beta@example.com |

These are fictional demonstration credentials, not real accounts. Production seeding is disabled unless `SEED_DEMO=true` is set. Do not use demo credentials for real users.

## Workflow

An instructor creates a round with a deadline. Students submit work in their own class. Once at least two students have submitted, an instructor assigns one reviewer to each submission. Reviewers read only work assigned to them and submit feedback before the deadline. The instructor releases feedback, after which each student can view feedback on their own work. The class page supports searching rounds by title.

Assignments are created in a circle: this prevents self-review and gives each submitted work one reviewer. The application rejects duplicate assignments and out-of-class reviewers. The instructor can assign reviewers once per round, so submit all work before assigning; late submissions are not automatically assigned. There is currently no registration, class management UI, file upload, password reset, email delivery, or reassignment interface. Accounts and memberships are seeded or managed through the Rails console.

## Tests

```sh
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber
```

On PowerShell use `$env:RAILS_ENV = 'test'` before preparing the test database, and remove it with `Remove-Item Env:RAILS_ENV` afterwards. RSpec runs SimpleCov and writes the line coverage report to `coverage/index.html`. A local run measured 83.44% line coverage (121 of 145 application lines). GitHub Actions runs both suites on pushes and pull requests. The linked CI run above applies to the deployed version; rerun and update the link if a different version is submitted.

## Development and testing evidence

The reviewer-assignment story was implemented with a circular assignment and then checked with RSpec examples for self-review, duplicate assignments and class membership. Request tests cover assignment, access and deadlines, while a Cucumber scenario follows the workflow from assignment through feedback release. The tests were added after the initial implementation, so this work should not be described as a test-first TDD iteration. A genuine test-first iteration is still needed to document that course requirement accurately.

## Submission details to complete

- Members: **to be supplied**
- Final graded commit and matching CI run: **confirm after the final changes and redeployment**
- Video link: **not yet recorded**
- Reused code and AI acknowledgement: Rails generated the application skeleton; OpenAI Codex assisted with implementation and documentation. Add any other reused material and course-required disclosures.

The application has not been independently security reviewed. Production requires `DATABASE_URL` for PostgreSQL and a securely generated `SECRET_KEY_BASE`. For a Render deployment, use `bash bin/render-build.sh` as the build command and `bundle exec rails server -b 0.0.0.0` as the start command, and set `RAILS_ENV=production` and `RAILS_SERVE_STATIC_FILES=true`. The build script runs migrations. Set `SEED_DEMO=true` only for the demo deployment; it resets demo-account passwords on each build. Demo accounts are public and must never contain real students' work. The current free PostgreSQL database expires on January 10, 2027. Keep the submitted version, CI result and deployment accessible through grading.
