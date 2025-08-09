defmodule SalaChat.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      SalaChat.Repo,
      SalaChatWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:sala_chat, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: SalaChat.PubSub},
      # Start a worker by calling: SalaChat.Worker.start_link(arg)
      # {SalaChat.Worker, arg},
      # Start to serve requests, typically the last entry
      SalaChatWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: SalaChat.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    SalaChatWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
