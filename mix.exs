defmodule PR.MixProject do
  use Mix.Project

  def project do
    [
      app: :pr,
      version: "0.1.0",
      elixir: "~> 1.20",
      elixirc_paths: elixirc_paths(Mix.env()),
      start_permanent: Mix.env() == :prod,
      aliases: aliases(),
      deps: deps(),
      releases: releases(),
      listeners: [Phoenix.CodeReloader]
    ]
  end

  # Configuration for the OTP application.
  #
  # Type `mix help compile.app` for more information.
  def application do
    [
      mod: {PR.Application, []},
      extra_applications: [:logger, :runtime_tools, :sentry]
    ]
  end

  # Specifies which paths to compile per environment.
  defp elixirc_paths(:test), do: ["lib", "test/support"]
  defp elixirc_paths(_), do: ["lib"]

  defp deps do
    [
      {:ecto_sql, "~> 3.10"},
      {:postgrex, ">= 0.0.0"},
      {:phoenix_pubsub, "~> 2.0"},
      {:jason, "~> 1.0"},
      {:oauth2, "~> 2.1"},
      {:certifi, "~> 2.2"},
      {:telemetry_poller, "~> 1.0"},
      {:telemetry_metrics, "~> 0.4"},
      {:phoenix, "~> 1.8.0"},
      {:phoenix_live_view, "~> 1.0"},
      {:phoenix_ecto, "~> 4.1"},
      {:phoenix_html, "~> 3.0"},
      {:phoenix_live_reload, "~> 1.2", only: :dev},
      {:gettext, "~> 0.11"},
      {:plug_cowboy, "~> 2.0"},
      {:ueberauth_google, "~> 0.8"},
      {:ex_machina, "~> 2.7", only: :test},
      {:timex, "~> 3.5"},
      {:logger_json, "~> 5.1"},
      {:esbuild, "~> 0.2", runtime: Mix.env() == :dev},
      {:dart_sass, "~> 0.8", runtime: Mix.env() == :dev},
      {:mix_test_watch, "~> 1.0", only: :dev, runtime: false},
      {:mock, "~> 0.3.6", only: :test},
      # mock pins meck 0.9, which does not compile on OTP 29
      {:meck, "~> 1.2", only: :test, override: true},
      {:heroicons, "~> 0.5"},
      {:libcluster, "~> 3.3"},
      {:sentry, "~> 14.1"},
      {:hackney, "~> 4.12"},
      {:quantum, "~> 3.0"},
      {:highlander, "~> 0.2"}
    ]
  end

  defp releases() do
    [
      pr: [
        version: "0.0.1",
        include_executables_for: [:unix],
        applications: [pr: :permanent]
      ]
    ]
  end

  defp aliases do
    [
      "ecto.setup": ["ecto.create", "ecto.migrate", "run priv/repo/seeds.exs"],
      "ecto.reset": ["ecto.drop", "ecto.setup"],
      test: ["ecto.create --quiet", "ecto.migrate", "test"],
      "assets.deploy": [
        "esbuild default --minify",
        # No dart sass here cos its done in the docker file
        # as the dart-sass lib didn't run in fly's builder env
        "phx.digest"
      ]
    ]
  end
end
