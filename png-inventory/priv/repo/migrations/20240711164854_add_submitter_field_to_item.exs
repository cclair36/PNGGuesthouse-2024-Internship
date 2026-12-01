defmodule InventoryManagement.Repo.Migrations.AddSubmitterFieldToItem do
  use Ecto.Migration

  def change do
    alter table("item") do
      add :submitter, :string
    end
  end
end
