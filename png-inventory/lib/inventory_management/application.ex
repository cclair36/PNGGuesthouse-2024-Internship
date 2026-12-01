defmodule InventoryManagement.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      InventoryManagementWeb.Telemetry,
      InventoryManagement.Repo,
      {DNSCluster, query: Application.get_env(:inventory_management, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: InventoryManagement.PubSub},
      # Start the Finch HTTP client for sending emails
      {Finch, name: InventoryManagement.Finch},
      # Start a worker by calling: InventoryManagement.Worker.start_link(arg)
      # {InventoryManagement.Worker, arg},
      # Start to serve requests, typically the last entry
      InventoryManagementWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: InventoryManagement.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    InventoryManagementWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
