defmodule InventoryManagement.Repo.Migrations.CreateIntake do
  use Ecto.Migration

  def change do
    create table(:intake) do
      add :occured_at, :naive_datetime
      add :price_at_intake, :float
      add :quantity, :integer
      add :submitter, :string
      add :notes, :text
      add :item_id, references(:item, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:intake, [:item_id])
  end
end
