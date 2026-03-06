import Config

config :hobonichi, Hobonichi.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "hobonichi_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

config :hobonichi, HobonichiWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "TwCqkR75zP98v0E2S3JGVgHQ21B4MBwi8ihpIvArc1LXaFLrslZszzWsBowRo1VK",
  server: false

config :logger, level: :warning

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view, :enable_expensive_runtime_checks, true
