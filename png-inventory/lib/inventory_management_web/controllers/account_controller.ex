defmodule InventoryManagementWeb.AccountController do
  use InventoryManagementWeb, :controller

  alias InventoryManagement.Finance
  alias InventoryManagement.Finance.Account

  def index(conn, _params) do
    account = Finance.list_account()
    render(conn, :index, account_collection: account)
  end

  def new(conn, _params) do
    changeset = Finance.change_account(%Account{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"account" => account_params}) do
    case Finance.create_account(account_params) do
      {:ok, account} ->
        conn
        |> put_flash(:info, "Account created successfully.")
        |> redirect(to: ~p"/account/#{account}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    account = Finance.get_account!(id)
    render(conn, :show, account: account)
  end

  def edit(conn, %{"id" => id}) do
    account = Finance.get_account!(id)
    p1 = Map.from_struct(account)
    p2 = Map.get(p1, :deleted_at, %{})
    if p2 == nil do
      changeset = Finance.change_account(account)
      render(conn, :edit, account: account, changeset: changeset)
    else
      conn
      |> put_flash(:error, "This account is deleted and not editable.")
      |> redirect(to: ~p"/account/")
    end
  end

  def update(conn, %{"id" => id, "account" => account_params}) do
    account = Finance.get_account!(id)

    case Finance.update_account(account, account_params) do
      {:ok, account} ->
        conn
        |> put_flash(:info, "Account updated successfully.")
        |> redirect(to: ~p"/account/#{account}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, account: account, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    account = Finance.get_account!(id)
    {:ok, _account} = Finance.delete_account(account)

    conn
    |> put_flash(:info, "Account deleted successfully.")
    |> redirect(to: ~p"/account")
  end
end
