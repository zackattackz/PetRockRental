defmodule PetRockRental.Secrets do
  use AshAuthentication.Secret

  def secret_for(
        [:authentication, :tokens, :signing_secret],
        PetRockRental.Accounts.User,
        _opts,
        _context
      ) do
    Application.fetch_env(:pet_rock_rental, :token_signing_secret)
  end
end
