defmodule InventoryManagement.Repo.Migrations.ChangeNaiveDateToUtc do
  use Ecto.Migration

  def change do
    alter table("disbursement") do
      modify :occured_at, :utc_datetime
    end
    alter table("item") do
      modify :price_updated, :utc_datetime
      modify :quantity_updated, :utc_datetime
      modify :deleted_at, :utc_datetime

    end

    alter table("intake") do
      modify :occured_at, :utc_datetime
    end

  end
end
