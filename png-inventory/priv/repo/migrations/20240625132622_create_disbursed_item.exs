defmodule InventoryManagement.Repo.Migrations.CreateDisbursedItem do
  use Ecto.Migration

  def change do
    create table(:disbursed_item) do
      add :quantity, :integer
      add :price_at_disbursement, :float #change
      add :item_id, references(:item, on_delete: :nothing)
      add :disbursement_id, references(:disbursement, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:disbursed_item, [:item_id])
    create index(:disbursed_item, [:disbursement_id])
  end
end
