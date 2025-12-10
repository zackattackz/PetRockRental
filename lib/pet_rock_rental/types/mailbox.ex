defmodule PetRockRental.Types.Mailbox do
  use Ash.Type.NewType,
    subtype_of: :tuple,
    constraints: [
      fields: [
        display: [type: :string],
        email:   [type: :string]
      ]
    ]
end
