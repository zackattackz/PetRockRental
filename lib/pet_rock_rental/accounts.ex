defmodule PetRockRental.Accounts do
  use Ash.Domain, otp_app: :pet_rock_rental, extensions: [AshAdmin.Domain]

  admin do
    show? true
  end

  resources do
    resource PetRockRental.Accounts.Token
    resource PetRockRental.Accounts.User do
      define :get_user_by_id, action: :read, get_by: :id
    end
  end
end
