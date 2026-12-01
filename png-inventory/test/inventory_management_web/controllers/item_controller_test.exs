defmodule InventoryManagementWeb.ItemControllerTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures
  import Ecto.Query

  alias InventoryManagement.Inventory.Item
  alias InventoryManagement.Repo
  alias InventoryManagement.Inventory.ItemHistory

  @create_attrs %{
    name: "some name",
    price: 120.5,
    quantity: 42,
    deleted_at: nil,
    submitter: "some submitter"
  }
  @update_attrs %{
    name: "some updated name",
    price: 456.7,
    quantity: 43,
    deleted_at: ~U[2024-06-24 15:13:00Z],
    submitter: "some submitter"
  }
  @invalid_attrs %{
    name: nil,
    price: nil,
    quantity: nil,
    deleted_at: 123,
    submitter: "some submitter"
  }

  describe "index" do
    setup [:create_item]

    @tag card: "8688vd9ev"
    test "lists all item", %{conn: conn, item: item} do
      conn = get(conn, ~p"/item")
      response = html_response(conn, 200)

      # Heading
      response =~ "Listing Item"

      # Table Columns
      response =~ ~r/price/i
      response =~ ~r/name/i
      response =~ ~r/quantity/i

      # Item Basic Data
      response =~ item.name
      response =~ to_string(item.price)
      response =~ to_string(item.quantity)

      # New Item Link
      response =~ "href=\"/item/new\""

      # Edit Item Link
      response =~ "href=\"/item/#{item.id}/edit\""
    end
  end

  describe "new item" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/item/new")
      assert html_response(conn, 200) =~ "New Item"
    end
  end

  describe "create item" do
    test "redirects to show when data is valid", %{conn: conn} do
      conn = post(conn, ~p"/item", item: @create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/item/#{id}"

      conn = get(conn, ~p"/item/#{id}")
      assert html_response(conn, 200) =~ "Item #{id}"
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/item", item: @invalid_attrs)
      assert html_response(conn, 200) =~ "New Item"
    end

    @tag card: "8688xv3pt"
    test "creates an item_history when creating a new item", %{conn: conn} do
      # Assert - No ItemHistory exists yet
      refute Repo.get_by(ItemHistory, action: "created")

      # Act - Create an item
      conn = post(conn, ~p"/item", item: @create_attrs)
      assert %{id: id} = redirected_params(conn)

      # Assert - ItemHistory with action: created exists for the item
      assert Repo.exists?(
               from h in ItemHistory, where: h.item_id == ^id and h.action == "created"
             )
    end
  end

  describe "edit item" do
    setup [:create_item]

    test "renders form for editing chosen item", %{conn: conn, item: item} do
      conn = get(conn, ~p"/item/#{item}/edit")
      assert html_response(conn, 200) =~ "Edit Item"
    end
  end

  describe "update item" do
    setup [:create_item]

    test "redirects when data is valid", %{conn: conn, item: item} do
      conn = put(conn, ~p"/item/#{item}", item: @update_attrs)
      assert redirected_to(conn) == ~p"/item/#{item}"

      conn = get(conn, ~p"/item/#{item}")
      assert html_response(conn, 200) =~ "some updated name"
    end

    test "renders errors when data is invalid", %{conn: conn, item: item} do
      conn = put(conn, ~p"/item/#{item}", item: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Item"
    end

    @tag card: "8688xv3pt"
    test "creates item_history with before & after values", %{conn: conn, item: item} do
      # Assert - No ItemHistory exists yet
      refute Repo.get_by(ItemHistory, action: "updated")

      # Act - Update an item
      put(conn, ~p"/item/#{item}", item: %{@update_attrs | deleted_at: nil})

      # Assert - An ItemHistory exists for the Item with before and after values
      # for the updated field
      value_before = item.name
      value_after = Item.normalize_item_name(@update_attrs.name)

      assert Repo.exists?(
               from h in ItemHistory,
                 where:
                   h.item_id == ^item.id and
                     h.action == "updated" and
                     h.field_name == "name" and
                     h.value_before == ^value_before and
                     h.value_after == ^value_after
             )
    end

    @tag card: "8688xv3pt"
    test "creates an item_history for each field which is changed", %{conn: conn, item: item} do
      # Assert - No ItemHistory exists yet
      refute Repo.get_by(ItemHistory, action: "updated")

      # Act - Update an item
      conn = put(conn, ~p"/item/#{item}", item: @update_attrs)

      # Act - Update N fields of an Item
      two_fields_updated_attrs = %{
        @create_attrs
        | price: @create_attrs.price + 50,
          quantity: @create_attrs.quantity + 50
      }

      put(conn, ~p"/item/#{item}", item: two_fields_updated_attrs)

      # Assert - 2 ItemHistory entries are created, each with the before and after
      # value for the field changed
      assert item_history_list = Repo.all(ItemHistory, item_id: item.id)
      assert Enum.count(item_history_list) == 2

      assert Enum.any?(item_history_list, fn h ->
               h.action == "updated" and
                 h.field_name == "price" and
                 h.value_before == @create_attrs.price and
                 h.value_after == two_fields_updated_attrs.price
             end)

      assert Enum.any?(item_history_list, fn h ->
               h.action == "updated" and
                 h.field_name == "quantity" and
                 h.value_before == @create_attrs.quantity and
                 h.value_after == two_fields_updated_attrs.quantity
             end)
    end
  end

  describe "delete item" do
    setup [:create_item]

    test "deletes chosen item", %{conn: conn, item: item} do
      conn = delete(conn, ~p"/item/#{item}")
      assert redirected_to(conn) == ~p"/item"

      assert_error_sent(404, fn ->
        get(conn, ~p"/item/#{item}")
      end)
    end

    @tag card: "8688xv3pt"
    test "creates an item_history for the deleted item", %{conn: conn, item: item} do
      # Assert - No Delete ItemHistory exists yet
      refute Repo.get_by(ItemHistory, action: "deleted")

      # Act - Delete the Item
      put(conn, ~p"/item/#{item}", item: %{@update_attrs | deleted_at: ~U[2024-01-23 15:13:00Z]})

      # Assert - An ItemHistory with action: deleted exists for the Item
      assert Repo.exists?(
               from h in ItemHistory, where: h.item_id == ^item.id and h.action == "deleted"
             )
    end
  end

  defp create_item(_) do
    item = item_fixture()
    %{item: item}
  end
end
