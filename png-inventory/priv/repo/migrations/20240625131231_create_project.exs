defmodule InventoryManagement.Repo.Migrations.CreateProject do
  use Ecto.Migration

  def change do
    create table(:project) do
      add :project_id, :string
      add :name, :string

      timestamps(type: :utc_datetime)
    end
  end
end
