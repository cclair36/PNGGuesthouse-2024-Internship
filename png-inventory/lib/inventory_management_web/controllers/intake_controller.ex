defmodule InventoryManagementWeb.IntakeController do
  use InventoryManagementWeb, :controller

  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.Intake

  def index(conn, _params) do
    intake = Inventory.list_intake()
    formatted_intakes = Enum.map(intake, fn intake ->
      %{intake | occured_at: format_date(intake.occured_at)}
    end)
    render(conn, :index, intake_collection: formatted_intakes)
  end

  def new(conn, _params) do
    changeset = Inventory.change_intake(%Intake{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"intake" => intake_params}) do
    updated_params =
    if intake_params["item_name"] != nil do
     new_item = Inventory.create_item(%{name: intake_params["item_name"], price: intake_params["price_at_intake"], quantity: intake_params["quantity"], occured_at: intake_params["occured_at"], submitter: intake_params["submitter"]})
     case new_item do
      {:ok, _item} ->
      item_struct = Kernel.elem(new_item, 1)
      time_in_png = Timex.now("Australia/Brisbane")
      Inventory.create_item_history(%{action: "created", submitter: intake_params["submitter"], occured_at: time_in_png, item_id: item_struct.id})
      Map.put(intake_params, "item_id", Map.get(item_struct, :id, %{}))

     {:error, _reason} ->
    intake_params
     end
  end
    Map.delete(updated_params, "item_name")
    case Inventory.create_intake(updated_params) do
      {:ok, intake} ->
        item_id_struct = Inventory.get_item!(updated_params["item_id"])
        original_price_of_item = Map.get(Map.from_struct(item_id_struct), :price, %{})
        original_quantity_of_item = Map.get(Map.from_struct(item_id_struct), :quantity, %{})
        new_quantity = original_quantity_of_item + String.to_integer(intake_params["quantity"])
        if (original_price_of_item != intake_params["price_at_intake"]) do
          Inventory.update_item(item_id_struct, %{price: intake_params["price_at_intake"], price_updated: intake_params["occured_at"], submitter: intake_params["submitter"]})
        end
        if intake_params["item_name"] == "" do
          Inventory.update_item(item_id_struct, %{quantity: new_quantity, quantity_updated: intake_params["occured_at"], submitter: intake_params["submitter"]})
        end
        Inventory.create_submitter_autocomplete(%{name: intake_params["submitter"]})
        conn
        |> put_flash(:info, "Intake created successfully.")
        |> redirect(to: ~p"/intake/#{intake}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    intake = Inventory.get_intake!(id)
    formatted_date = format_date(intake.occured_at)
    render(conn, :show, intake: intake, formatted_date: formatted_date)
  end

  defp format_date(date) do
    Timex.format!(date, "{0D} {Mfull} {YYYY}")
  end

  def edit(conn, %{"id" => id}) do
    intake = Inventory.get_intake!(id)
    changeset = Inventory.change_intake(intake)
    render(conn, :edit, intake: intake, changeset: changeset)
  end

  def update(conn, %{"id" => id, "intake" => intake_params}) do
    intake = Inventory.get_intake!(id)
    case Inventory.update_intake(intake, intake_params) do
      {:ok, intake} ->
        InventoryManagement.Inventory.create_submitter_autocomplete(%{name: intake_params["submitter"]})
        conn
        |> put_flash(:info, "Intake updated successfully.")
        |> redirect(to: ~p"/intake/#{intake}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, intake: intake, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    intake = Inventory.get_intake!(id)
    {:ok, _intake} = Inventory.delete_intake(intake)

    conn
    |> put_flash(:info, "Intake deleted successfully.")
    |> redirect(to: ~p"/intake")
  end
end
