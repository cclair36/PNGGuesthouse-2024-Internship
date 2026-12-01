defmodule InventoryManagement.Repo.Migrations.AddDeletedAtAccounts do
  use Ecto.Migration

  def change do
    alter table("account") do
      add :deleted_at, :utc_datetime
    end
  end
end
