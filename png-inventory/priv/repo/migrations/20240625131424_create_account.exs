defmodule InventoryManagement.Repo.Migrations.CreateAccount do
  use Ecto.Migration

  def change do
    create table(:account) do
      add :account_id, :string
      add :name, :string

      timestamps(type: :utc_datetime)
    end
  end
end
