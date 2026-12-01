defmodule InventoryManagement.Repo.Migrations.CreateDisbursement do
  use Ecto.Migration

  def change do
    create table(:disbursement) do
      add :occured_at, :naive_datetime
      add :recipient, :string
      add :submitter, :string
      add :item_id, references(:item, on_delete: :nothing)
      add :project_id, references(:project, on_delete: :nothing)
      add :account_id, references(:account, on_delete: :nothing)

      timestamps(type: :utc_datetime)
    end

    create index(:disbursement, [:item_id])
    create index(:disbursement, [:project_id])
    create index(:disbursement, [:account_id])
  end
end
