defmodule InventoryManagement.Inventory.Item do
  alias InventoryManagement.Inventory.DisbursedItem
  use Ecto.Schema
  import Ecto.Changeset

  schema "item" do
    field :name, :string
    field :price, :decimal
    field :quantity, :integer
    field :deleted_at, :utc_datetime
    field :submitter, :string

    has_many :disbursed_items, DisbursedItem, on_delete: :delete_all
    has_many :disbursements, through: [:disbursed_items, :disbursement]

    timestamps(type: :utc_datetime)
  end

  # ask what deleted_at does
  @doc false
  def changeset(item, attrs) do
    item
    |> cast(attrs, [:name, :price, :quantity, :deleted_at, :submitter])
    # |> update_change(:name, &String.trim/1)
    |> update_change(:name, &normalize_item_name/1)
    |> validate_required([:name, :price, :quantity, :submitter])
    |> unique_constraint(:name)
    # Ensure :price is present before trying to round
    |> update_change(:price, &Decimal.round(&1, 2))
    |> check_constraint(:quantity, name: :quantity_must_not_be_negative)
    |> update_change(
      :submitter,
      fn submitter ->
        submitter
        |> String.split(" ", [])
        |> Enum.map(&String.capitalize/1)
        |> Enum.join(" ")
      end
    )
  end

  def changeable_items(_changeset, attrs) do
    special_fields = Map.take(attrs, [:name, :price, :quantity, :deleted_at])
    special_fields
  end

  def normalize_item_name(name) when is_binary(name) do
    name
    |> String.split(" ", [])
    |> Enum.map(&String.capitalize/1)
    |> Enum.join(" ")
  end
end
