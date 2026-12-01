defmodule InventoryManagementWeb.ItemHistoryControllerTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures

  @create_attrs %{value_before: "some value_before", value_after: "some value_after", submitter: "some submitter", occured_at: ~U[2024-07-14 18:46:00Z]}
  @update_attrs %{value_before: "some updated value_before", value_after: "some updated value_after", submitter: "some updated submitter", occured_at: ~U[2024-07-15 18:46:00Z]}
  @invalid_attrs %{value_before: nil, value_after: nil, submitter: nil, occured_at: nil}

  describe "index" do
    test "lists all item_history", %{conn: conn} do
      conn = get(conn, ~p"/item_history")
      assert html_response(conn, 200) =~ "Listing Item history"
    end
  end

  describe "new item_history" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/item_history/new")
      assert html_response(conn, 200) =~ "New Item history"
    end
  end

  describe "create item_history" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/item_history", item_history: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/item_history/#{id}"

      conn = get(conn, ~p"/item_history/#{id}")
      assert html_response(conn, 200) =~ "Item history #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/item_history", item_history: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Item history"
    end
  end

  describe "edit item_history" do
    setup [:create_item_history]

    test "renders form for editing chosen item_history", %{conn: conn, item_history: item_history} do
      conn = get(conn, ~p"/item_history/#{item_history}/edit")
      assert html_response(conn, 200) =~ "Edit Item history"
    end
  end

  describe "update item_history" do
    setup [:create_item_history]

    test "redirects when data is valid", %{conn: conn, item_history: item_history} do
      conn = put(conn, ~p"/item_history/#{item_history}", item_history: @update_attrs)
      assert redirected_to(conn) == ~p"/item_history/#{item_history}"

      conn = get(conn, ~p"/item_history/#{item_history}")
      assert html_response(conn, 200) =~ "some updated value_before"
    end

    test "renders errors when data is invalid", %{conn: conn, item_history: item_history} do
      conn = put(conn, ~p"/item_history/#{item_history}", item_history: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Item history"
    end
  end

  describe "delete item_history" do
    setup [:create_item_history]

    test "deletes chosen item_history", %{conn: conn, item_history: item_history} do
      conn = delete(conn, ~p"/item_history/#{item_history}")
      assert redirected_to(conn) == ~p"/item_history"

      assert_error_sent 404, fn ->
        get(conn, ~p"/item_history/#{item_history}")
      end
    end
  end

  defp create_item_history(_) do
    item_history = item_history_fixture()
    %{item_history: item_history}
  end
end
