defmodule InventoryManagementWeb.ProjectController do
  use InventoryManagementWeb, :controller

  alias InventoryManagement.Finance
  alias InventoryManagement.Finance.Project

  def index(conn, _params) do
    project = Finance.list_project()
    render(conn, :index, project_collection: project)
  end

  def new(conn, _params) do
    changeset = Finance.change_project(%Project{})
    render(conn, :new, changeset: changeset)
  end

  def create(conn, %{"project" => project_params}) do
    case Finance.create_project(project_params) do
      {:ok, project} ->
        conn
        |> put_flash(:info, "Project created successfully.")
        |> redirect(to: ~p"/project/#{project}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :new, changeset: changeset)
    end
  end

  def show(conn, %{"id" => id}) do
    project = Finance.get_project!(id)
    render(conn, :show, project: project)
  end

  def edit(conn, %{"id" => id}) do
    project = Finance.get_project!(id)
    p1 = Map.from_struct(project)
    p2 = Map.get(p1, :deleted_at, %{})
    if p2 == nil do
      changeset = Finance.change_project(project)
      render(conn, :edit, project: project, changeset: changeset)
    else
      conn
      |> put_flash(:error, "This project is deleted and not editable.")
      |> redirect(to: ~p"/project/")
    end

  end

  def update(conn, %{"id" => id, "project" => project_params}) do
    project = Finance.get_project!(id)
    case Finance.update_project(project, project_params) do
      {:ok, project} ->
        conn
        |> put_flash(:info, "Project updated successfully.")
        |> redirect(to: ~p"/project/#{project}")

      {:error, %Ecto.Changeset{} = changeset} ->
        render(conn, :edit, project: project, changeset: changeset)
    end
  end

  def delete(conn, %{"id" => id}) do
    project = Finance.get_project!(id)
    {:ok, _project} = Finance.delete_project(project)

    conn
    |> put_flash(:info, "Project deleted successfully.")
    |> redirect(to: ~p"/project")
  end
end
