defmodule InventoryManagement.Inventory.SubmitterAutocomplete do
  use Ecto.Schema
  import Ecto.Changeset

  schema "submitter_autocomplete" do
    field(:name, :string)

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(submitter_autocomplete, attrs) do
    submitter_autocomplete
    |> cast(attrs, [:name])
    |> validate_required([:name])
    |> update_change(:name, &String.trim/1 )
    |> update_change(
      :name,
      fn name ->
        name
        |> String.split(" ", [])
        |> Enum.map(&String.capitalize/1)
        |> Enum.join(" ")
      end
    )
    |> unique_constraint(:name)
  end
end
