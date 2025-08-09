# This file is responsible for configuring your application
# and its dependencies with the aid of the Config module.
#
# This configuration file is loaded before any dependency and
# is restricted to this project.

# General application configuration
import Config

config :sala_chat,
  ecto_repos: [SalaChat.Repo],
  generators: [timestamp_type: :utc_datetime]

# Configures the endpoint
config :sala_chat, SalaChatWeb.Endpoint,
  url: [host: "localhost"],
  adapter: Bandit.PhoenixAdapter,
  render_errors: [
    formats: [json: SalaChatWeb.ErrorJSON],
    layout: false
  ],
  pubsub_server: SalaChat.PubSub,
  live_view: [signing_salt: "LoEJM43m"]

# Configures Elixir's Logger
config :logger, :console,
  format: "$time $metadata[$level] $message\n",
  metadata: [:request_id]

# Use Jason for JSON parsing in Phoenix
config :phoenix, :json_library, Jason

# Import environment specific config. This must remain at the bottom
# of this file so it overrides the configuration defined above.
import_config "#{config_env()}.exs"
