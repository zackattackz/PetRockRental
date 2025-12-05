defmodule PetRockRental.Accounts do
  use Ash.Domain, otp_app: :pet_rock_rental, extensions: [AshAdmin.Domain]

  admin do
    show? true
  end

  resources do
    resource PetRockRental.Accounts.Token
    resource PetRockRental.Accounts.User
  end
end
