defmodule InventoryManagementWeb.DisbursementHTML do
  use InventoryManagementWeb, :html

  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.Item

  embed_templates "disbursement_html/*"

  @doc """
  Renders a disbursement form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def disbursement_form(assigns)

  def project_dropdown(_changeset) do
    for %InventoryManagement.Finance.Project{id: project_id, name: name} <-
          InventoryManagement.Finance.list_project() do
      [key: name, value: project_id]
    end
  end

  def account_dropdown(_changeset) do
    for %InventoryManagement.Finance.Account{id: account_id, name: name} <-
          InventoryManagement.Finance.list_account() do
      [key: name, value: account_id]
    end
  end

  def item_checkboxes(%Ecto.Changeset{} = changeset) do
    disbursed_items =
      changeset
      |> Ecto.Changeset.get_field(:disbursed_items)
      |> Map.new(&{&1.item_id, &1.quantity})

    for %Item{id: id, name: name, quantity: item_stock} <- Inventory.list_item() do
      %{
        label: name,
        value: id,
        checked: Map.has_key?(disbursed_items, id),
        quantity: Map.get(disbursed_items, id, ""),
        item_stock: item_stock
      }
    end
    |> Enum.sort_by(& &1.checked, :desc)
  end
end
