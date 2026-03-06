#!/bin/bash
set -e

# Install Erlang and Elixir via ASDF
sudo apt-get update
sudo apt-get install -y unzip build-essential autoconf m4 libncurses5-dev \
  libwxgtk3.2-dev libwxgtk-webview3.2-dev libgl1-mesa-dev libglu1-mesa-dev \
  libpng-dev libssh-dev xsltproc fop libxml2-utils inotify-tools \
  postgresql postgresql-contrib

# Start PostgreSQL
sudo service postgresql start
sudo -u postgres psql -c "ALTER USER postgres PASSWORD 'postgres';" || true

# Install asdf
git clone https://github.com/asdf-vm/asdf.git ~/.asdf --branch v0.14.1 2>/dev/null || true
echo '. "$HOME/.asdf/asdf.sh"' >> ~/.bashrc
export PATH="$HOME/.asdf/shims:$HOME/.asdf/bin:$PATH"

# Install Erlang and Elixir
asdf plugin add erlang https://github.com/asdf-vm/asdf-erlang.git 2>/dev/null || true
asdf plugin add elixir https://github.com/asdf-vm/asdf-elixir.git 2>/dev/null || true

asdf install erlang 27.2
asdf global erlang 27.2
asdf install elixir 1.19.3-otp-27
asdf global elixir 1.19.3-otp-27

# Install hex and rebar
mix local.hex --force
mix local.rebar --force

# Install project dependencies
mix deps.get
mix ecto.setup
