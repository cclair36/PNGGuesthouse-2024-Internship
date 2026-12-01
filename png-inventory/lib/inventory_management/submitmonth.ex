defmodule InventoryManagement.Submitmonth do
  use Ecto.Schema
  import Ecto.Changeset

  embedded_schema do
    field :month, :date
  end

  @doc false
  def changeset(params) do
    %InventoryManagement.Submitmonth{}
    |> cast(params, [:month])
    |> validate_required([:month])
  end
end
