# StageReady

StageReady is a pre-show readiness management SaaS application for small production houses. It helps Production Managers and crew coordinate departmental checklists, production members and contacts, in-house equipment, external rentals, technical issues and final readiness approval.

This repository contains a solo project for CSCI3100 Software Engineering.

## Planned Technology

- Ruby 3.3.14
- Ruby on Rails 8.1
- PostgreSQL
- RSpec
- Cucumber
- SimpleCov
- GitHub Actions

## Project Status

Production creation, sign-in, crew lists, departmental checklists, equipment planning, issue reporting and Ready approval are implemented. Managers add crew and assign tasks. Crew can complete their assigned tasks and view the equipment plan for their shows.

Managers add or edit in-house inventory from **Equipment inventory** on the production list. From a show's **Equipment** page, they can reserve operational items and record external rentals. Reservations cover whole Hong Kong calendar dates, default to the show date, and include the end date. Overlapping bookings are rejected and cancelled records are kept. External rentals record vendor, gear, quantity and rental status. On a hosted PostgreSQL database, the migration requires permission to enable the trusted `btree_gist` extension.

Assigned crew and managers report Normal or Critical issues on **Issues**. Managers resolve issues with a resolution note. On **Show details**, **Mark Ready** requires completed mandatory tasks, no open Critical issues, operational and reserved required gear, and confirmed or received required rentals. A manager can mark a reservation or rental optional when it is no longer required. Approval history records the manager and time. A later change to readiness inputs requires another approval.

## Local Demo

With PostgreSQL running, prepare the database and choose a password for the fictional demo accounts. On macOS zsh:

```sh
rbenv exec ruby bin/rails db:prepare
read -rs 'STAGEREADY_DEMO_PASSWORD?Choose a local demo password (at least 12 characters): '
STAGEREADY_DEMO_PASSWORD="$STAGEREADY_DEMO_PASSWORD" rbenv exec ruby bin/rails db:seed
unset STAGEREADY_DEMO_PASSWORD
rbenv exec ruby bin/rails server -b 127.0.0.1
```

Visit `http://localhost:3000`. Use `pm.aurora@stage-ready.test` or `pm.northline@stage-ready.test` to manage shows for that company. The `crew.aurora@stage-ready.test` and `crew.northline@stage-ready.test` accounts are assigned to their company's demo show. Add `crew2.aurora@stage-ready.test` or `crew2.northline@stage-ready.test` from the **Crew list** to try the assignment workflow. The seed command sets the demo account passwords to the value you enter and can be rerun to reset them on your local machine.

From a second terminal, run the automated tests:

```sh
rbenv exec bundle exec rspec
rbenv exec bundle exec cucumber
```

## Disclaimer

StageReady is a course demonstration and is not an official production-management service. All demonstration organizations, productions, contacts and equipment records are synthetic.
