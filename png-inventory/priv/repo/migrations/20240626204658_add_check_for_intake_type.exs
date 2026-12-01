defmodule InventoryManagement.Repo.Migrations.AddCheckForIntakeType do
  use Ecto.Migration

  def change do
  alter table("intake") do
    add :is_case, :boolean
  end
  end
end
