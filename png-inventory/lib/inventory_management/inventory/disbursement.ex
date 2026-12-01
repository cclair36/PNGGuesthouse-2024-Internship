defmodule InventoryManagement.Inventory.Disbursement do
  use Ecto.Schema
  import Ecto.Changeset

  alias InventoryManagement.Inventory.DisbursedItem

  schema "disbursement" do
    field :occured_at, :date
    field :recipient, :string
    field :submitter, :string
    belongs_to :project, InventoryManagement.Finance.Project, foreign_key: :project_id
    belongs_to :account, InventoryManagement.Finance.Account, foreign_key: :account_id

    has_many :disbursed_items, DisbursedItem, on_replace: :delete, on_delete: :delete_all
    has_many :items, through: [:disbursed_items, :item]

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(disbursement, attrs) do
    disbursement
    |> cast(attrs, [:occured_at, :recipient, :submitter, :project_id, :account_id])
    |> validate_required([:occured_at, :recipient, :submitter, :project_id, :account_id])
    |> foreign_key_constraint(:project_id)
    |> foreign_key_constraint(:account_id)
    |> update_change(
      :submitter,
      fn submitter ->
        submitter
        |> String.split(" ", [])
        |> Enum.map(&String.capitalize/1)
        |> Enum.join(" ")
      end
    )

    # |> # <- maybe add
  end
end

# 1. Add associations
# 2. Change the cast/3
# 3. Add validations as needed
