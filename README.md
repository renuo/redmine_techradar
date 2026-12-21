# Redmine Tech Radar

A Redmine plugin that lets developers rate technologies on two axes — how well they know them ("Can") and how much they want to work with them ("Want") — and lets sales see the result as a scatter chart.

The plugin is the MVP version of Renuo's internal Tech Radar, ported from a Google Sheets prototype to a Redmine plugin so it can reuse the existing user list and permissions.

## Screenshots

The rating view shows one technology at a time. Two clicks (one for "Can", one for "Want") save a rating and move on to the next unrated technology.

![Rating view](docs/screenshots/rating.png)

The evaluation view shows every rating on a single chart. Two dropdowns filter the chart by technology or by person. A paginated table next to it lists the same ratings.

![Evaluation view](docs/screenshots/evaluation.png)

## Requirements

- Redmine 6.1
- Ruby 3.4
- PostgreSQL

## Installation

Clone the plugin into Redmine's `plugins` directory:

```sh
cd /path/to/redmine
git clone https://github.com/renuo/redmine_techradar.git plugins/redmine_techradar
```

Install the plugin's gems and run its migrations:

```sh
bundle install
bundle exec rake redmine:plugins:migrate
```

Load the seed data (two roles and a starter list of technologies):

```sh
bundle exec rake redmine_techradar:seed
```

## Configuration

The seed adds two roles:

| Role | Permissions |
| --- | --- |
| `Tech Radar Entwickler` | View Tech Radar, Rate technologies |
| `Tech Radar Sales` | View Tech Radar |

Assign one of these roles to each user under **Administration → Users → *(user)* → Projects → New**: pick any project and check the appropriate role. The permissions are global, so the project is just a vehicle for the role assignment. Sales users see only the evaluation chart; developers also see the rating view.

The seed roles don't include the third permission, `manage_technologies`, which lets users add, rename, and delete technologies. Redmine admins have it implicitly. All three permissions are global and can also be wired into your own custom roles under **Administration → Roles and permissions**.

### Test users

In the `development` and `test` environments the seed also creates a `tech-radar` project and one test user per role, each already assigned to that project. Both share the password `techradar123`. The seed skips them in every other environment, including production:

| Login | Role | Sees |
| --- | --- | --- |
| `techradar_dev` | `Tech Radar Entwickler` | Rating view and evaluation chart |
| `techradar_sales` | `Tech Radar Sales` | Evaluation chart only |

The starter list of technologies lives in [`db/seeds.rb`](db/seeds.rb). Edit the array and re-run the seed task to add or remove entries — the seed is idempotent (`find_or_create_by!`), so existing technologies stay untouched. Users with the *Manage technologies* permission can also manage technologies in the app under **Tech Radar → Technologies**.

## Usage

Open Redmine and click **Tech Radar** in the top menu.

- **Rate:** Pick a "Can" level and a "Want" level for each technology. The rating saves on the second click and the next unrated technology shows up. Use **Skip** to come back to a technology later, or **Back** to revisit the previous one.
- **Evaluation:** A scatter chart shows every rating. Without filters, each point is the average rating for one technology across everyone (the centroid). Filter by technology to see how every developer rated it; filter by person to see one developer's ratings.
- **Technologies** (requires *Manage technologies*): Add, rename, and delete technologies. Deleting a technology also deletes all of its ratings.

## Development

Start the Redmine server:

```sh
bundle exec rails server
```

Run the tests:

```sh
bundle exec rake redmine:plugins:test NAME=redmine_techradar RAILS_ENV=test
```

The plugin uses Minitest (the Redmine default) and Rails system tests with a headless Chrome driver. Tests live under [`test/unit`](test/unit), [`test/functional`](test/functional), and [`test/system`](test/system).

Style is checked with the Redmine RuboCop config:

```sh
bundle exec rubocop
```

## Copyright

© 2026 Renuo AG
