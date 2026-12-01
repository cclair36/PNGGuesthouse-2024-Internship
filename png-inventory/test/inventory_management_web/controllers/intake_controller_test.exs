defmodule InventoryManagementWeb.IntakeControllerTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures
  import InventoryManagement.TestUtilities

  require Decimal

  alias InventoryManagement.Repo
  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.{Intake, Item}

  @update_attrs %{
    occured_at: ~D[2024-06-24],
    price_at_intake: 456.7,
    quantity: 43,
    submitter: "some updated submitter",
    notes: "some updated notes"
  }
  @invalid_attrs %{
    occured_at: nil,
    price_at_intake: nil,
    quantity: nil,
    submitter: nil,
    notes: nil
  }

  describe "index" do
    test "lists all intake", %{conn: conn} do
      conn = get(conn, ~p"/intake")
      assert html_response(conn, 200) =~ "Listing Intake"
    end
  end

  describe "new intake" do
    @tag card: "8688vc6tm"
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/intake/new")
      assert html_response(conn, 200) =~ "New Intake"
    end

    @tag card: "8688vcncx"
    test "contains all item names", %{conn: conn} do
      # Act - Request the new page
      conn = get(conn, ~p"/intake/new")
      response = html_response(conn, 200)

      # Assert - all item names are contained in the HTML somewhere
      assert contains_all_item_names(response)
    end

    @doc """
    We don't have UI tests, so here we simply look for the words "case" and
    "individual" as a proxy for having each method to input item quantity and price
    """
    @tag card: "8688vc6tm"
    test "contains 'case' and 'individual'", %{conn: conn} do
      # Act - Request the new page
      conn = get(conn, ~p"/intake/new")
      response = html_response(conn, 200)

      assert response =~ ~r/case/i
      assert response =~ ~r/individual/i
    end
  end

  describe "create intake" do
    @describetag card: "8688vc0gc"
    setup [:create_attrs]

    @tag card: "8688vc6tm"
    test "redirects to show when data is valid", %{conn: conn, create_attrs: create_attrs} do
      conn = post(conn, ~p"/intake", intake: create_attrs)

      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/intake/#{id}"

      conn = get(conn, ~p"/intake/#{id}")
      response = html_response(conn, 200)

      # Intake Title is Present
      assert response =~ "Intake"

      # Intake Fields are Present
      for field <- Map.values(create_attrs) do
        assert response =~ to_string(field)
      end
    end

    @tag card: "8688vc6tm"
    test "renders errors when data is invalid", %{conn: conn} do
      # Act
      conn = post(conn, ~p"/intake", intake: @invalid_attrs)

      # Assert
      response = html_response(conn, 200)
      assert response =~ "New Intake"
      assert response =~ ~r/error/i
    end

    test "renders errors when intake has no item", %{conn: conn, create_attrs: create_attrs} do
      # Act
      conn = post(conn, ~p"/intake", intake: Map.merge(create_attrs, %{item_id: nil, item: nil}))

      # Assert
      assert html_response(conn, 200) =~ ~r/error/i
    end

    test "price is a decimal with two decimal places", %{conn: conn, create_attrs: create_attrs} do
      # Act
      price_at_intake_input = 1234.5678
      price_at_intake_expected = Decimal.new("1234.57")

      conn =
        post(conn, ~p"/intake", intake: %{create_attrs | price_at_intake: price_at_intake_input})

      assert %{id: id} = redirected_params(conn)

      %Intake{price_at_intake: price_at_intake_real} = Inventory.get_intake!(id)

      # Assert
      assert Decimal.is_decimal(price_at_intake_real)
      assert Decimal.equal?(price_at_intake_real, price_at_intake_expected)
    end

    test "updates its item's price", %{conn: conn, create_attrs: create_attrs} do
      # Act
      new_price = 100
      conn = post(conn, ~p"/intake", intake: %{create_attrs | price_at_intake: new_price})

      assert %{id: id} = redirected_params(conn)

      %Intake{item: %Item{price: item_price}} =
        Inventory.get_intake!(id)
        |> Repo.preload(:item)

      # Assert
      assert Decimal.is_decimal(item_price)
      assert Decimal.equal?(new_price, item_price)
    end

    test "creates an item and an item_history if the item is new", %{
      conn: conn,
      create_attrs: create_attrs
    } do
      # Act - Create a new Item
      new_item = item_fixture()
      conn = post(conn, ~p"/intake", intake: Map.merge(create_attrs, %{item: new_item}))
      assert %{id: intake_id} = redirected_params(conn)

      # Assert - An Item was created
      assert %Intake{item: %Item{}} =
               Inventory.get_intake!(intake_id)
               |> Repo.preload(:item)

      # Assert - An item_history should be created with action of "create"
      history =
        Item
        |> Repo.get(new_item.id)
        |> Repo.preload(:item_history)
        |> Enum.count()

      assert Enum.count(history) == 1
      assert %Item{} = Enum.find(history, &(&1.action == "create"))
    end

    test "does not create an item_history if the item is not new", %{
      conn: conn,
      create_attrs: create_attrs
    } do
      # Act
      new_item = item_fixture()
      post(conn, ~p"/intake", intake: Map.merge(create_attrs, %{item: new_item}))
      post(conn, ~p"/intake", intake: Map.merge(@update_attrs, %{item: new_item}))

      # Assert - The second intake with the same item should not create an
      # additional item_history
      assert 1 ==
               Item
               |> Repo.get(new_item.id)
               |> Repo.preload(:item_history)
               |> Enum.count()
    end
  end

  describe "edit intake" do
    @describetag card: "8688va423"
    setup [:create_intake]

    test "renders form for editing chosen intake", %{conn: conn, intake: intake} do
      conn = get(conn, ~p"/intake/#{intake}/edit")
      assert html_response(conn, 200) =~ "Edit Intake"
    end

    @tag card: "8688vcncx"
    test "contains all item names", %{conn: conn, intake: intake} do
      conn = get(conn, ~p"/intake/#{intake}/edit")
      response = html_response(conn, 200)

      assert contains_all_item_names(response)
    end

    @doc """
    We don't have UI tests, so here we simply look for the words "case" and
    "individual" as a proxy for having each method to input item quantity and price
    """
    @tag card: "8688vc6tm"
    test "contains 'case' and 'individual'", %{conn: conn, intake: intake} do
      # Act - Request the edit page
      conn = get(conn, ~p"/intake/#{intake}/edit")
      response = html_response(conn, 200)

      assert response =~ ~r/case/i
      assert response =~ ~r/individual/i
    end
  end

  describe "update intake" do
    @describetag card: "8688va423"
    setup [:create_intake]

    test "redirects when data is valid", %{conn: conn, intake: intake} do
      conn = put(conn, ~p"/intake/#{intake}", intake: @update_attrs)
      assert redirected_to(conn) == ~p"/intake/#{intake}"

      conn = get(conn, ~p"/intake/#{intake}")
      assert html_response(conn, 200) =~ "some updated submitter"
    end

    test "renders errors when data is invalid", %{conn: conn, intake: intake} do
      conn = put(conn, ~p"/intake/#{intake}", intake: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Intake"
    end
  end

  describe "delete intake" do
    setup [:create_intake]

    test "deletes chosen intake", %{conn: conn, intake: intake} do
      conn = delete(conn, ~p"/intake/#{intake}")
      assert redirected_to(conn) == ~p"/intake"

      assert_error_sent(404, fn ->
        get(conn, ~p"/intake/#{intake}")
      end)
    end
  end

  defp create_intake(_) do
    intake = intake_fixture()
    %{intake: intake}
  end

  defp create_attrs(_) do
    %Item{id: id} = item_fixture()

    create_attrs = %{
      occured_at: ~D[2024-06-23],
      price_at_intake: 120.5,
      quantity: 42,
      submitter: "some submitter",
      notes: "some notes",
      item_id: id
    }

    %{create_attrs: create_attrs}
  end
end
