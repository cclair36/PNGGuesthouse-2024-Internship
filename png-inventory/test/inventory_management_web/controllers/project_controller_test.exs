defmodule InventoryManagementWeb.ProjectControllerTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.FinanceFixtures

  @create_attrs %{name: "some name", project_id: "some project_id"}
  @update_attrs %{name: "some updated name", project_id: "some updated project_id"}
  @invalid_attrs %{name: nil, project_id: nil}

  describe "index" do
    @describetag card: "8688xfkn6"

    test "lists all project", %{conn: conn} do
      conn = get(conn, ~p"/project")
      assert html_response(conn, 200) =~ "Listing Project"
    end
  end

  describe "new project" do
    @describetag card: "8688xfkn6"

    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/project/new")
      assert html_response(conn, 200) =~ "New Project"
    end
  end

  describe "create project" do
    @describetag card: "8688xfkn6"

    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/project", project: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/project/#{id}"

      conn = get(conn, ~p"/project/#{id}")

      # Assert - Page contains name provided in input
      assert html_response(conn, 200) =~ "Project #{@create_attrs.name}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/project", project: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Project"
    end
  end

  describe "edit project" do
    setup [:create_project]

    @tag card: "8688xfkn6"
    test "renders form for editing chosen project", %{conn: conn, project: project} do
      conn = get(conn, ~p"/project/#{project}/edit")
      assert html_response(conn, 200) =~ "Edit #{project.name}"
    end
  end

  describe "update project" do
    setup [:create_project]

    test "redirects when data is valid", %{conn: conn, project: project} do
      conn = put(conn, ~p"/project/#{project}", project: @update_attrs)
      assert redirected_to(conn) == ~p"/project/#{project}"

      conn = get(conn, ~p"/project/#{project}")
      assert html_response(conn, 200) =~ "some updated name"
    end

    test "renders errors when data is invalid", %{conn: conn, project: project} do
      conn = put(conn, ~p"/project/#{project}", project: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit #{project.name}"
    end
  end

  describe "delete project" do
    setup [:create_project]

    test "deletes chosen project", %{conn: conn, project: project} do
      conn = delete(conn, ~p"/project/#{project}")
      assert redirected_to(conn) == ~p"/project"

      assert_error_sent(404, fn ->
        get(conn, ~p"/project/#{project}")
      end)
    end
  end

  defp create_project(_) do
    project = project_fixture()
    %{project: project}
  end
end
