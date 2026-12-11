# Feedback Hub

A web application for collecting and managing product feedback through a structured review workflow. Built with Ruby on Rails.

## Features

- Submit feedback with title and description
- Validation to ensure data integrity
- A status workflow (submitted → under review → planned → shipped, with a declined path and reopen support) enforced by a state machine that only permits valid transitions
- View all feedback and drill into individual items
- Status transitions driven directly by the state machine, so the UI only ever offers legal next steps

## Tech Stack

- Ruby on Rails 8
- PostgreSQL
- Ruby 3.2

## Planned

- AI-assisted categorization of incoming feedback, with human-in-the-loop review and an audit trail of suggestions versus confirmed values

## Getting Started

```bash
bundle install
bin/rails db:create db:migrate
bin/rails server
```

Then visit `http://localhost:3000/feedbacks`.