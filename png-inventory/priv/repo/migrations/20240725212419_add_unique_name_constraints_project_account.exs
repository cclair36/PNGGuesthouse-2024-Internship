defmodule InventoryManagement.Repo.Migrations.AddUniqueNameConstraintsProjectAccount do
  use Ecto.Migration

  def change do
    create unique_index("account", [:account_id, :name], name: :unique_account_name_index)

    create unique_index("project", [:project_id, :name], name: :unique_project_name_index)
  end
end
