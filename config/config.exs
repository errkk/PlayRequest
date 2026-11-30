# This file is responsible for configuring your umbrella
# and **all applications** and their dependencies with the
# help of Mix.Config.
#
# Note that all applications in your umbrella share the
# same configuration and dependencies, which is why they
# all use the same configuration file. If you want different
# configurations or dependencies per app, it is best to
# move said applications out of the umbrella.
import Config

# Configure Mix tasks and generators
config :pr,
  ecto_repos: [PR.Repo],
  playlist_name: "PlayRequest",
  soundcloud_playlist_name: "sonosnow",
  default_provider: "spotify",
  timezone: "Europe/London",
  env: config_env(),
  sleep: 5_000

# Configures the endpoint
config :pr, PRWeb.Endpoint,
  url: [host: "localhost"],
  secret_key_base: "MBQFquRClfM/IuOPei8yy0dwxawJRGOnuEH4zbPsKx7+PPc3UWVYJqKufr76yDbe",
  render_errors: [
    formats: [html: PRWeb.ErrorHTML],
    layout: {PRWeb.Layouts, :error}
  ],
  pubsub_server: PR.PubSub,
  live_view: [
    signing_salt: "SECRET_SALT"
  ],
  # This is overriden in prod config
  force_ssl: false

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id, :playback_state, :error_mode, :error]

config :logger_json, :backend,
  metadata: :all,
  json_encoder: Jason,
  formatter: LoggerJSON.Formatters.BasicLogger

config :oauth2, adapter: Tesla.Adapter.Hackney

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

config :ueberauth, Ueberauth,
  providers: [
    google: {Ueberauth.Strategy.Google, [default_scope: "email profile"]}
  ]

config :esbuild,
  version: "0.12.18",
  default: [
    args: ~w(js/app.js --bundle --target=es2016 --outdir=../priv/static/assets),
    cd: Path.expand("../assets", __DIR__),
    env: %{"NODE_PATH" => Path.expand("../deps", __DIR__)}
  ]

config :dart_sass,
  version: "1.97.3",
  default: [
    args: ~w(css/app.scss ../priv/static/assets/app.css),
    cd: Path.expand("../assets", __DIR__)
  ]

config :pr, PR.Scheduler,
  run_strategy: {Quantum.RunStrategy.Local, :cluster},
  timezone: "Europe/London",
  jobs: [
    {"@daily", {PR.Music, :clear_playlist, []}},
    {"0 8 * * *", {PR.Worker.GroupCheck, :run, []}}
  ]

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
