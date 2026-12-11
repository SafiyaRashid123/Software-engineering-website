# Peerloop

Peerloop is my course demonstration of a peer-feedback service for CUHK classes. It is not an official CUHK service and is not connected to CUHK systems. It gives instructors a place to create feedback rounds, and students a place to submit work and review their assigned peers. Each class has its own members and rounds.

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

All demo accounts, classes, submissions and feedback must use fictional data. Do not enter real passwords, private academic records or sensitive personal information. Production seeding is disabled unless `SEED_DEMO=true` is set.

The student display names are Satoru Gojo (`alex`), Nobita Nobi (`sam`), and Tanjiro Kamado (`jordan`). The same fictional names are used in both classes with separate accounts.

## Workflow

An instructor creates a round with a deadline. Students submit work in their own class. Once at least two students have submitted, an instructor assigns one reviewer to each submission. Reviewers read only work assigned to them and submit feedback before the deadline. The instructor releases feedback, after which each student can view feedback on their own work. The class page supports searching rounds by title.

The first set of assignments is created in a circle, so each submission has one reviewer and nobody reviews their own work. If another student submits before the deadline, the app assigns an eligible peer with the fewest existing reviews. Existing assignments and feedback stay in place. Results cannot be released before reviewers are assigned. A mistakenly released round with no assignments can be reopened by its instructor. The app rejects submissions after results are released, and it reports an error if no eligible reviewer remains.

There is no registration, class membership management screen, file upload, password reset, email delivery, or reassignment interface. Accounts and class memberships are seeded or managed through the Rails console. An instructor can start the initial assignment once per round.

## Tests

```sh
RAILS_ENV=test bin/rails db:prepare
bundle exec rspec
bundle exec cucumber
```

On PowerShell use `$env:RAILS_ENV = 'test'` before preparing the test database, and remove it with `Remove-Item Env:RAILS_ENV` afterwards. RSpec runs SimpleCov and writes the line coverage report to `coverage/index.html`. The latest local run measured 95.45% line coverage (168 of 176 application lines). GitHub Actions runs both suites on pushes and pull requests. The CI link above is for the currently deployed version, which predates the latest local changes.

## Development and testing evidence

For the reviewer-assignment story, I used a circular assignment and added checks for self-review, duplicates, class membership, and submissions received after assignments. Request tests also cover access, invalid input and deadlines. A Cucumber scenario follows the workflow from assigning reviewers through releasing feedback.

## Submission details to complete

- Member: Safiya Rashdi
- Final graded commit and matching CI run: **confirm after the final changes and redeployment**
- Video link: **not yet recorded**
- Reused code and AI acknowledgement: Rails generated the application skeleton; OpenAI Codex assisted with implementation and documentation. Add any other reused material and course-required disclosures.

The application has not been independently security reviewed. Production requires `DATABASE_URL` for PostgreSQL and a securely generated `SECRET_KEY_BASE`. For a Render deployment, use `bash bin/render-build.sh` as the build command and `bundle exec rails server -b 0.0.0.0` as the start command, and set `RAILS_ENV=production` and `RAILS_SERVE_STATIC_FILES=true`. The build script runs migrations. Set `SEED_DEMO=true` only for the demo deployment; it resets demo-account passwords on each build. Demo accounts are public and must never contain real students' work. The current free PostgreSQL database expires on January 10, 2027. Keep the submitted version, CI result and deployment accessible through grading.
