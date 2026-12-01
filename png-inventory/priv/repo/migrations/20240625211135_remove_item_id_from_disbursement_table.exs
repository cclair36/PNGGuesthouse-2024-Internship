defmodule InventoryManagement.Repo.Migrations.RemoveItemIdFromDisbursementTable do
  use Ecto.Migration

  def change do
    alter table("disbursement") do
      remove :item_id
    end
  end
end
