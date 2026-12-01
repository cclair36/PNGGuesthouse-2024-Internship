defmodule InventoryManagementWeb.ComponentsTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures

  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.Item

  @doc """
  Proxy for <.table> CoreComponent test. This tests a page which contains the
  table component
  """
  describe "table component" do
    @describetag card: "8688yqnta"

    @empty_message ~r/no \w+ yet/i

    test "shows an 'empty' message when the Item table has no rows", %{conn: conn} do
      # Act - Don't create any items, then visit the Items index view
      conn = get(conn, ~p"/item/")
      response = html_response(conn, 200)

      # Assert - the Items index contains the empty message and no <table>
      refute response =~ "<table"
      assert response =~ @empty_message
    end

    test "shows rows when the item table has rows", %{conn: conn} do
      # Arrange - Create an item
      %Item{name: item_name} = item_fixture()

      # Assert - At least one item exists
      assert Enum.count(Inventory.list_item()) > 0

      # Act - Access the Items index view
      conn = get(conn, ~p"/item/")
      response = html_response(conn, 200)

      # Assert - the empty message is not present, but a <table> with the
      # item name is present
      refute response =~ @empty_message
      assert response =~ "<table"
      assert response =~ item_name
    end
  end
end
