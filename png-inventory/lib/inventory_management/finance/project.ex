defmodule InventoryManagement.Finance.Project do
  use Ecto.Schema
  import Ecto.Changeset

  schema "project" do
    field :name, :string
    field :project_id, :string
    field :deleted_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(project, attrs) do
    project
    |> cast(attrs, [:project_id, :name, :deleted_at])
    |> validate_required([:project_id, :name])
    |> unique_constraint(:project_id)
    |> unique_constraint(:name)
  end
end
