defmodule PetRockRental.Mail do
  use Ash.Domain,
    otp_app: :pet_rock_rental

  resources do
    resource PetRockRental.Mail.Mail do
      define :enqueue_mail, action: :enqueue
    end
  end
end
