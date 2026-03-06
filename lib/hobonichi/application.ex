defmodule Hobonichi.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      HobonichiWeb.Telemetry,
      Hobonichi.Repo,
      {DNSCluster, query: Application.get_env(:hobonichi, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Hobonichi.PubSub},
      HobonichiWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: Hobonichi.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    HobonichiWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
