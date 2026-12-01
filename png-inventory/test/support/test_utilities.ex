defmodule InventoryManagement.TestUtilities do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures

  alias InventoryManagement.Inventory

  def contains_all_item_names(html) when is_binary(html) do
    not_normalized = MapSet.new([" not capitalized ", "    whitespace", "\ttab Whitespace"])
    yes_normalized = MapSet.new(["Not Capitalized", "Whitespace", "Tab Whitespace"])

    # Arrange - Add some items to find in the HTML later
    for name <- not_normalized do
      item_fixture(%{name: name})
    end

    # Assert - All item names are normalized and present in the HTML
    all_items =
      Inventory.list_item()
      |> MapSet.new(& &1.name)

    assert all_items === yes_normalized
    assert Enum.count(all_items) > 0

    for item_name <- all_items do
      assert html =~ item_name
    end
  end
end
