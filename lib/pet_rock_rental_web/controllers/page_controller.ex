defmodule PetRockRentalWeb.PageController do
  use PetRockRentalWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
