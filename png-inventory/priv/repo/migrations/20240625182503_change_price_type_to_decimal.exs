defmodule InventoryManagement.Repo.Migrations.ChangePriceTypeToDecimal do
  use Ecto.Migration

  def change do
    alter table("item") do
      modify :price, :decimal
    end
    alter table("intake") do
      modify :price_at_intake, :decimal
    end
    alter table("disbursed_item") do
      modify :price_at_disbursement, :decimal
    end
  end
end
