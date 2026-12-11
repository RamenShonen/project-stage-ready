# StageReady

StageReady is a pre-show readiness management SaaS application for small production houses. It helps Production Managers and crew coordinate departmental checklists, production members and contacts, in-house equipment, external rentals, technical issues and final readiness approval.

CSCI3100 Software Engineering · Option F (Open Topic) · Tam Chi Yan (solo).

## Runtime and test tools

- Ruby 3.3.14
- Ruby on Rails 8.1.4.1
- PostgreSQL 17
- RSpec
- Cucumber
- SimpleCov
- GitHub Actions

## Project Status

Production creation, sign-in, crew lists, departmental checklists, equipment planning, issue reporting and Ready approval are implemented. Managers add crew and assign tasks. Crew can complete their assigned tasks and view the equipment plan for their shows.

Managers add or edit in-house inventory from **Equipment inventory** on the production list. From a show's **Equipment** page, they can reserve operational items and record external rentals. Reservations cover whole Hong Kong calendar dates, default to the show date, and include the end date. Overlapping bookings are rejected and cancelled records are kept. External rentals record vendor, gear, quantity and rental status. On a hosted PostgreSQL database, the migration requires permission to enable the trusted `btree_gist` extension.

Assigned crew and managers report Normal or Critical issues on **Issues**. Managers resolve issues with a resolution note. On **Show details**, **Mark Ready** requires completed mandatory tasks, no open Critical issues, operational and reserved required gear, and confirmed or received required rentals. A manager can mark a reservation or rental optional when it is no longer required. Approval history records the manager and time. A later change to readiness inputs requires another approval.

## Local setup and demo

Install Ruby 3.3.14 (pinned by `.ruby-version`) and start PostgreSQL 17. In the cloned repository on macOS zsh with rbenv, install the gems and prepare the database:

```sh
rbenv exec bundle install
rbenv exec ruby bin/rails db:prepare
```

Run the first line below separately, then enter a password for the fictional local accounts. Use a new password created only for StageReady.

```sh
read -rs 'STAGEREADY_DEMO_PASSWORD?Choose a local demo password (at least 12 characters): '
```

```sh
STAGEREADY_DEMO_PASSWORD="$STAGEREADY_DEMO_PASSWORD" rbenv exec ruby bin/rails db:seed
unset STAGEREADY_DEMO_PASSWORD
rbenv exec ruby bin/rails server -b 127.0.0.1
```

Visit `http://localhost:3000`. The same fictional accounts are available in the local and hosted demos:

| Production house | Production Manager | Assigned Crew |
| --- | --- | --- |
| Aurora Live | `pm.aurora@stage-ready.test` | `crew.aurora@stage-ready.test` |
| Northline Events | `pm.northline@stage-ready.test` | `crew.northline@stage-ready.test` |

Additional Crew accounts are `crew2.aurora@stage-ready.test` and `crew2.northline@stage-ready.test`. Assign them to a show from **Crew list**. The local demo uses the password entered above. The hosted demo uses a separate demo-only password provided to graders through the course submission channel.

## Tests and coverage

With PostgreSQL running, use a fresh checkout or fresh coverage directory to reproduce the merged SimpleCov line coverage:

```sh
rbenv exec ruby bin/rails db:test:prepare
COVERAGE=1 rbenv exec bundle exec rspec --format documentation
COVERAGE=1 rbenv exec bundle exec cucumber --format progress --publish-quiet
```

The two suites use the test database. The combined local baseline is **95.98% Ruby line coverage (430/448)** across `app/**/*.rb`, with **51 RSpec examples** and **4 Cucumber scenarios** passing. Open `coverage/index.html` after the second suite, or download the `stage-ready-coverage` artifact from the [CI runs for main](https://github.com/RamenShonen/project-stage-ready/actions/workflows/ci.yml?query=branch%3Amain+event%3Apush). For grading, select the run whose commit matches the submitted SHA.

One TDD/BDD example is the Ready gate. The acceptance scenario has Crew report a Critical issue and verifies a manager's approval is rejected until that issue is resolved. The RSpec request tests separately exercise required tasks, equipment, rentals and direct requests from the wrong role or company. The implementation rechecks those conditions on the server before saving an approval.

## Hosted demo and submission

**Deployed URL:** [StageReady course demo](https://stageready-course-demo.onrender.com/)

To reproduce the hosted setup, create a [Render Blueprint](https://render.com/docs/infrastructure-as-code) from this repository's `main` branch. Its `render.yaml` creates one web service and one private-network PostgreSQL database. Supply a fresh `STAGEREADY_DEMO_PASSWORD` in Render. Render generates the signing secret and supplies the internal database URL. The build compiles assets, prepares the database and seeds the labeled course demo.

For submission, verify the GitHub CI run for the final `main` commit and deploy that exact SHA using **Manual Deploy → Deploy a specific commit**. Record the 2–3 minute demonstration on that deployment. Include the repository URL, exact SHA, matching CI run URL, deployed URL and accessible video in the course submission. Share the demo password privately through the course submission channel. Keep the deployment available through grading. Render Free Postgres expires 30 days after creation.

Suggested video sequence: identify StageReady and the show, log in as Crew to complete a task and report a Critical issue, switch to the PM and show the blocked Ready action, then resolve the issue and approve. Confirm any required rental on the Equipment page if it remains a blocker. Keep the browser's password entry hidden and verify the video link works for the graders.

## Known limitations

This demo uses seeded accounts and one crew call time per production. It does not implement a standalone external-contact directory, individual call times, or automated vendor bookings. Rental status records are managed manually.

## Development contributions and acknowledgements

I led StageReady's product decisions, feature verification, and release. I applied the iterative development and testing practices by defining the pre-show workflow, testing features in the browser as both a Production Manager and a Crew member, running RSpec and Cucumber, and reviewing GitHub Actions before merging feature pull requests. I also deployed the course demo on Render.

I used OpenAI Codex to check the files, interpret Ruby documentation, and research deployment options. Codex also assisted with planning, drafting and revising parts of the Rails implementation and automated tests, and troubleshooting CI.

The project uses the Rails-generated application skeleton, RSpec Rails, Cucumber Rails, SimpleCov, and the Render Rails deployment documentation.

## Disclaimer

StageReady is a course demonstration and is not an official production-management service. All demonstration organizations, productions, contacts and equipment records are synthetic.
