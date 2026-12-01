defmodule InventoryManagement.Repo.Migrations.CreateItemHistory do
  use Ecto.Migration

  def change do
    create table(:item_history) do
      add :action, :string
      add :field_name, :string
      add :value_before, :string
      add :value_after, :string
      add :submitter, :string
      add :item_id, references(:item, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:item_history, [:item_id])
  end
end
