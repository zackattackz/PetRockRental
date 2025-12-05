import Config
config :pet_rock_rental, Oban, testing: :manual
config :pet_rock_rental, token_signing_secret: "lLvcb4sGPP0kkU/5HhzmnCUYtfkTu6TF"
config :bcrypt_elixir, log_rounds: 1
config :ash, policies: [show_policy_breakdowns?: true], disable_async?: true

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :pet_rock_rental, PetRockRental.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "pet_rock_rental_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :pet_rock_rental, PetRockRentalWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "Sj/j9Z9UCH3OiqixmyzCqTekxlqVrATv2rC19Ng5Ir4wFvIQ2kDvWnINTkUEU9qi",
  server: false

# In test we don't send emails
config :pet_rock_rental, PetRockRental.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
