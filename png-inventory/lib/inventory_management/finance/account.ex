defmodule InventoryManagement.Finance.Account do
  use Ecto.Schema
  import Ecto.Changeset

  schema "account" do
    field :name, :string
    field :account_id, :string
    field :deleted_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(account, attrs) do
    account
    |> cast(attrs, [:account_id, :name, :deleted_at])
    |> validate_required([:account_id, :name])
    |> unique_constraint(:account_id)
    |> unique_constraint(:name)


  end
end
