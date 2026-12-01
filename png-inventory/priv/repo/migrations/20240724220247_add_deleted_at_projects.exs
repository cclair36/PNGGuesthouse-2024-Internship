defmodule InventoryManagement.Repo.Migrations.AddDeletedAtProjects do
  use Ecto.Migration

  def change do
    alter table("project") do
      add :deleted_at, :utc_datetime
    end
  end
end
