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

Production creation, sign-in, and production access by company and role are implemented.

## Local Demo

With PostgreSQL running, prepare the database and choose a password for the fictional demo accounts. On macOS zsh:

```sh
rbenv exec ruby bin/rails db:prepare
read -rs 'STAGEREADY_DEMO_PASSWORD?Choose a local demo password (at least 12 characters): '
STAGEREADY_DEMO_PASSWORD="$STAGEREADY_DEMO_PASSWORD" rbenv exec ruby bin/rails db:seed
unset STAGEREADY_DEMO_PASSWORD
rbenv exec ruby bin/rails server -b 127.0.0.1
```

Visit `http://localhost:3000`. Use `pm.aurora@stage-ready.test` or `pm.northline@stage-ready.test` to manage shows for that company. Use `crew.aurora@stage-ready.test` or `crew.northline@stage-ready.test` to view that company's assigned demo show. The seed command sets all four passwords to the value you enter and can be rerun to reset them on your local machine.

From a second terminal, run the automated tests:

```sh
rbenv exec bundle exec rspec
rbenv exec bundle exec cucumber
```

## Disclaimer

StageReady is a course demonstration and is not an official production-management service. All demonstration organizations, productions, contacts and equipment records are synthetic.
