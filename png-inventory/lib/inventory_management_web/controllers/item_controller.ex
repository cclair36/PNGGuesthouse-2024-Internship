defmodule InventoryManagementWeb.ItemController do
  use InventoryManagementWeb, :controller
  use Timex
  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.Item

  def index(conn, _params) do
    item = Inventory.list_item()
    render(conn, :index, item_collection: item)
  end

  def new(conn, _params) do
    changeset = Inventory.change_item(%Item{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"item" => item_params}) do
    case Inventory.create_item(item_params) do
      {:ok, item} ->
        Inventory.create_item_history(%{action: "created", submitter: item_params["submitter"], occured_at: item.inserted_at, item_id: item.id})
        conn
        |> put_flash(:info, "Item created successfully.")
        |> redirect(to: ~p"/item/#{item}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    item = Inventory.get_item!(id)
    render(conn, :show, item: item)
  end

  def edit(conn, %{"id" => id}) do
    item = Inventory.get_item!(id)
    p1 = Map.from_struct(item)
    p2 = Map.get(p1, :deleted_at, %{})
    if p2 == nil do
    changeset = Inventory.change_item(item)
    render(conn, :edit, item: item, changeset: changeset)
    else
      conn
      |> put_flash(:error, "This item is deleted and not editable.")
      |> redirect(to: ~p"/item/")
  end
end

  def update(conn, %{"id" => id, "item" => item_params}) do
   item_prev = Inventory.get_item!(id)
   if Map.get(item_prev, :deleted_at) != nil do
    conn
      |> put_flash(:error, "This item is deleted and not editable.")
      |> redirect(to: ~p"/item/")
  else
    case Inventory.update_item(item_prev, item_params) do
      {:ok, item} ->
        Inventory.create_submitter_autocomplete(%{name: item_params["submitter"]})
        p20 = MapDiff.diff(item_prev, item)
        p5 = Inventory.Item.changeable_items({@changeset}, item)
        Enum.map(p5, fn {k, _v} ->
          p4 = Map.get(p20, :changed, %{})
          if p4 != :equal do
          p2 = Map.get(Map.get(Map.get(p20, :value, %{}), k, %{}), :changed, %{})
          if p2 == :map_change or p2 == :primitive_change do
            if item_prev.deleted_at == nil and item.deleted_at !=nil do
              Inventory.create_item_history(%{action: "deleted", submitter: item_params["submitter"], occured_at: item.updated_at, item_id: item.id})
            else
              Inventory.create_item_history(%{action: "updated", submitter: item_params["submitter"], field_name: to_string(k), value_before: to_string(Map.get(item_prev, k, %{})), value_after: to_string(Map.get(item, k, %{})), occured_at: item.updated_at, item_id: item.id})
            end
          end
        end
        end)
        #add feature that shows different flash for deleted/updated
       conn
        |> put_flash(:info, "Item updated successfully.")
        |> redirect(to: ~p"/item/#{item}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, item: item_prev, changeset: changeset)
    end
  end
  end

  #UNUSED
  def delete(conn, %{"id" => id}) do
    item = Inventory.get_item!(id)
    Inventory.create_item_history(%{action: "deleted", submitter: "untracked"})
    Inventory.delete_item(item)
    conn
    |> put_flash(:info, "Item deleted successfully.")
    |> redirect(to: ~p"/item")
  end
end
