# Peerloop

Peerloop is a small class-based peer-feedback application for the CUHK software engineering project. Instructors create rounds, students submit text and review assigned peers, and instructors release feedback to its authors.

## Stack

Ruby 3.3.8, Rails 7.1, SQLite, RSpec, Cucumber and GitHub Actions. Rails provides database migrations, server-side sessions and request testing; RSpec and Cucumber support unit and acceptance testing. SQLite is convenient for local setup, but production deployment requires persistent database storage.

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

On PowerShell use `$env:RAILS_ENV = 'test'` before preparing the test database, and remove it with `Remove-Item Env:RAILS_ENV` afterwards. RSpec runs SimpleCov and writes the line coverage report to `coverage/index.html`. A local run measured 83.44% line coverage (121 of 145 application lines); rerun it against the final submitted commit. GitHub Actions is configured to run both suites on pushes and pull requests; a CI result is not available until the repository is pushed.

## Submission details to complete

- Members: **to be supplied**
- GitHub repository and exact commit SHA: **not yet published**
- CI run for the submitted commit: **not yet available**
- Deployed URL: **not yet deployed**
- Video link: **not yet recorded**
- TDD/BDD iteration: document an actual iteration and its test/implementation history before submission. Do not invent a retrospective test-first history.
- Reused code and AI acknowledgement: Rails generated the application skeleton; OpenAI Codex assisted with implementation and documentation. Add any other reused material and course-required disclosures.

The application has not yet been deployed or independently security reviewed. Configure a durable production database and secure secret management before deployment. Keep the submitted version, CI result and deployment accessible to the teaching team through grading.
