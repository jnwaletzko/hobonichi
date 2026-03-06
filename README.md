# Hobonichi

A daily planner web app inspired by the Hobonichi Techo, built with Elixir, Phoenix LiveView, and Tailwind CSS.

## Philosophy

Like the physical Hobonichi Techo, this planner embraces the principle of **one day, one page** — giving each day dedicated space for scheduling, intention-setting, notes, and reflection.

## Features

- **Daily view** with date navigation
- **Mood tracking** to capture how you feel each day
- **Daily intention** space for setting your focus
- **Hourly schedule** (6 AM to 11 PM)
- **Free-form notes** section
- **Evening reflection** for end-of-day gratitude and learning
- **Real-time updates** via Phoenix LiveView

## Development

### With DevContainers (recommended)

Open this repo in GitHub Codespaces or VS Code with the Dev Containers extension. The devcontainer will automatically install Elixir, Erlang, PostgreSQL, and all dependencies.

### Manual Setup

Requirements: Elixir 1.17+, Erlang/OTP 27+, PostgreSQL, Node.js 22+

```bash
mix setup       # Install deps, create DB, run migrations, build assets
mix phx.server  # Start the development server
```

Visit [`localhost:4000`](http://localhost:4000) in your browser.

## Deployment

This app is configured for deployment on [Fly.io](https://fly.io):

```bash
fly launch     # First-time setup
fly deploy     # Subsequent deploys
```

## Branch Deployments

This project supports branch deployments via Fly.io. Each pull request can be deployed to a preview environment for testing before merging.

## Tech Stack

- **Elixir** 1.19 / **Erlang** OTP 27
- **Phoenix** 1.7 / **LiveView** 1.0+
- **PostgreSQL** for data persistence
- **Tailwind CSS** for styling
- **Bandit** HTTP server
- **Fly.io** for deployment
