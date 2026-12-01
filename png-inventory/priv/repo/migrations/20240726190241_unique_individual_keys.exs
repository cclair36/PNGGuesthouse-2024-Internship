defmodule InventoryManagement.Repo.Migrations.UniqueIndividualKeys do
  use Ecto.Migration

  def change do

    create unique_index(:project, :project_id)
    create unique_index(:project, :name)
    create unique_index(:account, :account_id)
    create unique_index(:account, :name)

  end
end
