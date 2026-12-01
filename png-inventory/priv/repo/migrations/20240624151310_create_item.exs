defmodule InventoryManagement.Repo.Migrations.CreateItem do
  use Ecto.Migration
  def change do
    create table(:item) do
      add :name, :string
      add :price, :float
      add :price_updated, :naive_datetime
      add :quantity, :integer
      add :quantity_updated, :naive_datetime
      add :deleted_at, :naive_datetime
      timestamps(type: :utc_datetime)
    end
    create unique_index(:item, [:name])
  end
end
