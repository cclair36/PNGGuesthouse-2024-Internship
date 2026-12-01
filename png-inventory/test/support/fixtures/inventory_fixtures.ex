defmodule InventoryManagement.InventoryFixtures do
  @moduledoc """
  This module defines test helpers for creating
  entities via the `InventoryManagement.Inventory` context.
  """

  import InventoryManagement.FinanceFixtures

  alias InventoryManagement.Finance.{Project, Account}
  alias InventoryManagement.Inventory.{Item}

  @doc """
  Generate a unique item name.
  """
  def unique_item_name, do: "some name#{System.unique_integer([:positive])}"

  @doc """
  Generate a item.
  """
  def item_fixture(attrs \\ %{}) do
    {:ok, item} =
      attrs
      |> Enum.into(%{
        name: unique_item_name(),
        price: 120.5,
        quantity: 42,
        deleted_at: nil,
        submitter: "some submitter"
      })
      |> InventoryManagement.Inventory.create_item()

    item
  end

  @doc """
  Generate a intake.
  """
  def intake_fixture(attrs \\ %{}) do
    # Create fresh Item to use with Intake
    %Item{id: item_id} = item_fixture()

    {:ok, intake} =
      attrs
      |> Enum.into(%{
        notes: "some notes",
        occured_at: ~D[2024-06-23],
        price_at_intake: 120.5,
        quantity: 42,
        submitter: "some submitter",
        item_id: item_id
      })
      |> InventoryManagement.Inventory.create_intake()

    intake
  end

  @doc """
  Generate a unique submitter_autocomplete name.
  """
  def unique_submitter_autocomplete_name, do: "some name#{System.unique_integer([:positive])}"

  @doc """
  Generate a submitter_autocomplete.
  """
  def submitter_autocomplete_fixture(attrs \\ %{}) do
    {:ok, submitter_autocomplete} =
      attrs
      |> Enum.into(%{
        name: unique_submitter_autocomplete_name()
      })
      |> InventoryManagement.Inventory.create_submitter_autocomplete()

    submitter_autocomplete
  end

  @doc """
  Generate a disbursement.
  """
  def disbursement_fixture(attrs \\ %{}) do
    %Project{id: project_id} = project_fixture()
    %Account{id: account_id} = account_fixture()

    {:ok, disbursement} =
      attrs
      |> Enum.into(%{
        occured_at: ~D[2024-06-24],
        recipient: "some recipient",
        submitter: "some submitter",
        project_id: project_id,
        account_id: account_id
      })
      |> InventoryManagement.Inventory.create_disbursement()

    disbursement
  end

  @doc """
  Generate a item_history.
  """
  def item_history_fixture(attrs \\ %{}) do
    {:ok, item_history} =
      attrs
      |> Enum.into(%{
        action: "updated",
        field_name: "price",
        value_after: "some value_after",
        occured_at: ~U[2024-07-14 18:46:00Z],
        value_before: "some value_before",
        submitter: "some submitter"
      })
      |> InventoryManagement.Inventory.create_item_history()

    item_history
  end

  @doc """
  Generate a disbursed_item.
  """
  def disbursed_item_fixture(attrs \\ %{}) do
    {:ok, disbursed_item} =
      attrs
      |> Enum.into(%{
        price_at_disbursement: "120.5",
        quantity: 42
      })
      |> InventoryManagement.Inventory.create_disbursed_item()

    disbursed_item
  end
end
