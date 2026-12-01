defmodule InventoryManagement.Inventory.Intake do
  use Ecto.Schema
  import Ecto.Changeset

  schema "intake" do
    field :occured_at, :date
    field :price_at_intake, :decimal
    field :quantity, :integer
    field :submitter, :string
    field :notes, :string
    belongs_to :item, InventoryManagement.Inventory.Item, foreign_key: :item_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(intake, attrs) do
    intake
    |> cast(attrs, [:occured_at, :price_at_intake, :quantity, :submitter, :notes, :item_id])
    |> validate_required([:occured_at, :price_at_intake, :quantity, :submitter, :item_id])
    |> validate_number(:quantity, greater_than: 0)
    |> foreign_key_constraint(:item_id)
    # Ensure :price_at_intake is present before trying to round
    |> update_change(:price_at_intake, &Decimal.round(&1, 2))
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
end
