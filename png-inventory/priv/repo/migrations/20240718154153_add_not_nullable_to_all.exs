defmodule InventoryManagement.Repo.Migrations.AddNotNullableToAll do
  use Ecto.Migration

  def change do
    alter table("submitter_autocomplete") do
      modify :name, :string, null: false
    end

    alter table("disbursed_item") do
      modify :quantity, :integer, null: false
      modify :price_at_disbursement, :decimal, null: false
    end

    alter table("project") do
      modify :name, :string, null: false
      modify :project_id, :string, null: false
    end

    alter table("account") do
      modify :name, :string, null: false
      modify :account_id, :string, null: false
    end

    alter table("item") do
      modify :name, :string, null: false
      modify :price, :decimal, null: false
      modify :quantity, :integer, null: false
      modify :submitter, :string, null: false
    end

    alter table("intake") do
      modify :occured_at, :date, null: false
      modify :price_at_intake, :decimal, null: false
      modify :quantity, :integer, null: false
      modify :submitter, :string, null: false
      remove :is_case
    end

    alter table("item_history") do
      modify :action, :string, null: false
      modify :submitter, :string, null: false
      modify :occured_at, :utc_datetime, null: false
    end
  end
end
