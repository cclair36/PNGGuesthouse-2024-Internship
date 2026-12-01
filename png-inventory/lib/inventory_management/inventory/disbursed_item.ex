defmodule InventoryManagement.Inventory.DisbursedItem do
  use Ecto.Schema
  import Ecto.Changeset

  alias InventoryManagement.Inventory.{Item, Disbursement}

  schema "disbursed_item" do
    field :quantity, :integer
    field :price_at_disbursement, :decimal

    belongs_to :item, Item
    belongs_to :disbursement, Disbursement

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(disbursed_item, attrs) do
    disbursed_item
    |> cast(attrs, [:quantity, :price_at_disbursement, :item_id, :disbursement_id])
    |> validate_required([:quantity, :price_at_disbursement, :item_id, :disbursement_id])
    |> validate_number(:quantity, greater_than: 0)
    # Ensure :price_at_intake is present before trying to round
    |> update_change(:price_at_disbursement, &Decimal.round(&1, 2))
    |> foreign_key_constraint(:item_id)
    |> foreign_key_constraint(:disbursement_id)
  end
end
