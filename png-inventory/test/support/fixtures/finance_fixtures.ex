defmodule InventoryManagement.FinanceFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `InventoryManagement.Finance` context.
  """

  @doc """
  Generate a project.
  """
  def project_fixture(attrs \\ %{}) do
    {:ok, project} =
      attrs
      |> Enum.into(%{
        name: "some name",
        project_id: "some project_id"
      })
      |> InventoryManagement.Finance.create_project()

    project
  end

  @doc """
  Generate a account.
  """
  def account_fixture(attrs \\ %{}) do
    {:ok, account} =
      attrs
      |> Enum.into(%{
        account_id: "some account_id",
        name: "some name"
      })
      |> InventoryManagement.Finance.create_account()

    account
  end
end
