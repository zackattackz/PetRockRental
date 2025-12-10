defmodule PetRockRental.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      PetRockRentalWeb.Telemetry,
      PetRockRental.Repo,
      {DNSCluster, query: Application.get_env(:pet_rock_rental, :dns_cluster_query) || :ignore},
      {Oban,
       AshOban.config(
         Application.fetch_env!(:pet_rock_rental, :ash_domains),
         Application.fetch_env!(:pet_rock_rental, Oban),
         require?: Application.get_env(:pet_rock_rental, :oban_require, true)
       )},
      {Phoenix.PubSub, name: PetRockRental.PubSub},
      # Start a worker by calling: PetRockRental.Worker.start_link(arg)
      # {PetRockRental.Worker, arg},
      # Start to serve requests, typically the last entry
      PetRockRentalWeb.Endpoint,
      {AshAuthentication.Supervisor, [otp_app: :pet_rock_rental]}
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: PetRockRental.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    PetRockRentalWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
