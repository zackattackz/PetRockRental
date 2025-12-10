defmodule PetRockRental.AshObanActorPersister do
  use AshOban.ActorPersister

  def store(%PetRockRental.Accounts.User{id: id}), do: %{"type" => "user", "id" => id}

  def lookup(%{"type" => "user", "id" => id}), do: PetRockRental.Accounts.get_user_by_id(id)

  # This allows you to set a default actor
  # in cases where no actor was present
  # when scheduling.
  def lookup(nil), do: {:ok, :internal}
end
