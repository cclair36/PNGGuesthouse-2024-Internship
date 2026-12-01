defmodule InventoryManagementWeb.IntakeHTML do
  use InventoryManagementWeb, :html

  embed_templates "intake_html/*"

  @doc """
  Renders a intake form.
  """
  attr :changeset, Ecto.Changeset, required: true
  attr :action, :string, required: true

  def intake_form(assigns)

  def submitter_dropdown(_changeset) do
    for %InventoryManagement.Inventory.SubmitterAutocomplete{id: id, name: name} <-
          InventoryManagement.Inventory.list_submitter_autocomplete() do
      [key: name, value: id]
    end
  end

  def item_dropdown(_changeset, options \\ []) do
    include_deleted = Keyword.get(options, :include_deleted, false) != false

    Enum.map(
      InventoryManagement.Inventory.list_item(include_deleted: include_deleted),
      fn
        %InventoryManagement.Inventory.Item{id: id, name: name, deleted_at: nil} ->
          [key: id, value: "#{name}#{}"]

        %InventoryManagement.Inventory.Item{id: id, name: name, deleted_at: _deleted_at} ->
          [key: id, value: "#{name} (Deleted)"]
      end
    )
    |> Enum.sort_by(&Keyword.get(&1, :value), :asc)
  end
end
