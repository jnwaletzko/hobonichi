import Config

config :hobonichi,
  ecto_repos: [Hobonichi.Repo],
  generators: [timestamp_type: :utc_datetime]

config :hobonichi, HobonichiWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [html: HobonichiWeb.ErrorHTML, json: HobonichiWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: Hobonichi.PubSub,
  live_view: [signing_salt: "JdtUTap2"]

config :esbuild,
  version: "0.21.5",
  hobonichi: [
    args:
      ~w(js/app.js --bundle --target=es2017 --outdir=../priv/static/assets --external:/fonts/* --external:/images/*),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

config :tailwind,
  version: "3.4.17",
  hobonichi: [
    args: ~w(
      --config=tailwind.config.js
      --input=css/app.css
      --output=../priv/static/assets/app.css
    ),
    cd: Path.expand("../assets", __DIR__)
  ]

config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

config :phoenix, :json_library, Jason

import_config "#{config_env()}.exs"
