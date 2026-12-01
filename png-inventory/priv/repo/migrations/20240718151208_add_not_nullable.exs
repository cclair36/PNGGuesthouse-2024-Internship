defmodule InventoryManagement.Repo.Migrations.AddNotNullable do
  use Ecto.Migration

  def change do
    alter table("disbursement") do
      modify :occured_at, :date, null: false
      modify :recipient, :string, null: false
      modify :submitter, :string, null: false
    end
  end
end
