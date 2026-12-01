defmodule InventoryManagement.Repo.Migrations.ChangeDateTime do
  use Ecto.Migration

  def change do
    alter table("disbursement") do
      modify :occured_at, :date
    end

    alter table("intake") do
      modify :occured_at, :date
    end

    alter table("item") do
      remove :price_updated
      remove :quantity_updated
    end

    alter table("item_history") do
      add :occured_at, :utc_datetime
    end
  end
end
