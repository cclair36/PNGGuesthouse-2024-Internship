defmodule InventoryManagementWeb.DisbursementController do
  use InventoryManagementWeb, :controller

  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.Disbursement

  def index(conn, _params) do
    disbursement = Inventory.list_disbursement()

    formatted_disbursements =
      Enum.map(disbursement, fn disbursement ->
        %{disbursement | occured_at: format_date(disbursement.occured_at)}
      end)

    render(conn, :index, disbursement_collection: formatted_disbursements)
  end

  def new(conn, _params) do
    changeset = Disbursement.changeset(%Disbursement{}, %{})
    render(conn, :new, changeset: changeset)
  end

  # def create_submitter_autocomplete(attrs \\ %{})
  def create(conn, %{"disbursement" => disbursement_params}) do
    case Inventory.create_disbursement(disbursement_params) do
      {:ok, disbursement} ->
        Inventory.create_submitter_autocomplete(%{name: disbursement_params["submitter"]})
        conn
        |> put_flash(:info, "Disbursement created successfully.")
        |> redirect(to: ~p"/disbursement/#{disbursement}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    disbursement = Inventory.get_disbursement!(id)
    formatted_date = format_date(disbursement.occured_at)
    render(conn, :show, disbursement: disbursement, formatted_date: formatted_date)
  end

  defp format_date(date) do
    Timex.format!(date, "{0D} {Mfull} {YYYY}")
  end

  def edit(conn, %{"id" => id}) do
    disbursement = Inventory.get_disbursement!(id)
    changeset = Disbursement.changeset(disbursement, %{})
    render(conn, :edit, disbursement: disbursement, changeset: changeset)
  end

  def update(conn, %{"id" => id, "disbursement" => disbursement_params}) do
    disbursement = Inventory.get_disbursement!(id)

    case Inventory.update_disbursement(disbursement, disbursement_params) do
      {:ok, disbursement} ->
        Inventory.create_submitter_autocomplete(%{name: disbursement_params["submitter"]})
        conn
        |> put_flash(:info, "Disbursement updated successfully.")
        |> redirect(to: ~p"/disbursement/#{disbursement}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, disbursement: disbursement, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    disbursement = Inventory.get_disbursement!(id)
    {:ok, _disbursement} = Inventory.delete_disbursement(disbursement)

    conn
    |> put_flash(:info, "Disbursement deleted successfully.")
    |> redirect(to: ~p"/disbursement")
  end
end
