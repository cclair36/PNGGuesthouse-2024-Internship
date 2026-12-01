defmodule InventoryManagement.Repo.Migrations.ForeignKeyNotNull do
  use Ecto.Migration

  def change do
    alter table("item_history") do
      modify :item_id, references(:item, on_delete: :nothing),
        null: false,
        from: references(:item, on_delete: :nothing)
    end

    alter table("intake") do
      modify :item_id, references(:item, on_delete: :nothing),
        null: false,
        from: references(:item, on_delete: :nothing)
    end

    alter table("disbursed_item") do
      modify :item_id, references(:item, on_delete: :nothing),
        null: false,
        from: references(:item, on_delete: :nothing)

      modify :disbursement_id, references(:disbursement, on_delete: :nothing),
        null: false,
        from: references(:disbursement, on_delete: :nothing)
    end

    alter table("disbursement") do
      modify :project_id, references(:project, on_delete: :nothing),
        null: false,
        from: references(:project, on_delete: :nothing)

      modify :account_id, references(:account, on_delete: :nothing),
        null: false,
        from: references(:account, on_delete: :nothing)
    end
  end
end
