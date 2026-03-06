import Config

config :hobonichi, Hobonichi.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "hobonichi_dev",
  stacktrace: true,
  show_sensitive_data_on_connection_error: true,
  pool_size: 10

config :hobonichi, HobonichiWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4000],
  check_origin: false,
  code_reloader: true,
  debug_errors: true,
  secret_key_base: "+IkFVCvsCNrbfg7IXEHCUyX8J82lD/bwG0O3xCumhjUH3XmsRc1x7xZxYY22Erh4",
  watchers: [
    esbuild: {Esbuild, :install_and_run, [:hobonichi, ~w(--sourcemap=inline --watch)]},
    tailwind: {Tailwind, :install_and_run, [:hobonichi, ~w(--watch)]}
  ]

config :hobonichi, HobonichiWeb.Endpoint,
  live_reload: [
    patterns: [
      ~r"priv/static/(?!uploads/).*(js|css|png|jpeg|jpg|gif|svg)$",
      ~r"lib/hobonichi_web/(controllers|live|components)/.*(ex|heex)$"
    ]
  ]

config :hobonichi, dev_routes: true

config :logger, :console, format: "[$level] $message\n"

config :phoenix, :stacktrace_depth, 20

config :phoenix, :plug_init_mode, :runtime

config :phoenix_live_view, :debug_heex_annotations, true
