defmodule InventoryManagement.InventoryTest do
  use InventoryManagement.DataCase

  import InventoryManagement.InventoryFixtures

  alias InventoryManagement.Inventory

  alias InventoryManagement.Inventory.{
    ItemHistory,
    Intake,
    Disbursement,
    Item,
    SubmitterAutocomplete
  }

  describe "item" do
    @invalid_attrs %{
      name: nil,
      price: nil,
      quantity: nil,
      deleted_at: 123,
      submitter: nil
    }

    @tag card: "8688vd9ev"
    test "list_item/0 returns all item" do
      item = item_fixture()
      assert Inventory.list_item() == [item]
    end

    test "get_item!/1 returns the item with given id" do
      item = item_fixture()
      assert Inventory.get_item!(item.id) == item
    end

    test "create_item/1 with valid data creates a item" do
      valid_attrs = %{
        name: "some name",
        price: 120.5,
        quantity: 42,
        deleted_at: nil,
        submitter: "some submitter"
      }

      assert {:ok, %Item{} = item} = Inventory.create_item(valid_attrs)
      assert item.name == "some name"
      assert item.price == 120.5
      assert item.quantity == 42
      assert item.deleted_at == nil
    end

    test "create_item/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_item(@invalid_attrs)
    end

    test "update_item/2 with valid data updates the item" do
      item = item_fixture()

      update_attrs = %{
        name: "some updated name",
        price: 456.7,
        quantity: 43,
        deleted_at: ~U[2024-06-24 15:13:00Z]
      }

      assert {:ok, %Item{} = item} = Inventory.update_item(item, update_attrs)
      assert item.name == "some updated name"
      assert item.price == 456.7
      assert item.quantity == 43
      assert item.deleted_at == ~U[2024-06-24 15:13:00Z]
    end

    test "update_item/2 with invalid data returns error changeset" do
      item = item_fixture()
      assert {:error, %Ecto.Changeset{}} = Inventory.update_item(item, @invalid_attrs)
      assert item == Inventory.get_item!(item.id)
    end

    test "delete_item/1 deletes the item" do
      item = item_fixture()
      assert {:ok, %Item{}} = Inventory.delete_item(item)
      assert_raise Ecto.NoResultsError, fn -> Inventory.get_item!(item.id) end
    end

    test "change_item/1 returns a item changeset" do
      item = item_fixture()
      assert %Ecto.Changeset{} = Inventory.change_item(item)
    end
  end

  describe "intake" do
    @invalid_attrs %{
      occured_at: nil,
      price_at_intake: nil,
      quantity: nil,
      submitter: nil,
      notes: nil
    }

    test "list_intake/0 returns all intake" do
      # Arrange - Create an Intake
      intake = intake_fixture()

      # Act - Retrieve all Items, ignoring their :item association contents
      from_database =
        Inventory.list_intake()
        |> Enum.map(fn i -> Ecto.reset_fields(i, [:item]) end)

      # Assert - List is just the one Intake
      assert from_database == [intake]
    end

    test "get_intake!/1 returns the intake with given id" do
      # Arrange - Create an Intake
      intake = intake_fixture()

      # Assert - Intake exists, ignoring the :item association contents
      assert Inventory.get_intake!(intake.id)
             |> Ecto.reset_fields([:item]) == intake
    end

    test "create_intake/1 with valid data creates a intake" do
      valid_attrs = %{
        occured_at: ~D[2024-06-23],
        price_at_intake: 120.5,
        quantity: 42,
        submitter: "some submitter",
        notes: "some notes"
      }

      assert {:ok, %Intake{} = intake} = Inventory.create_intake(valid_attrs)
      assert intake.occured_at == ~D[2024-06-23]
      assert intake.price_at_intake == 120.5
      assert intake.quantity == 42
      assert intake.submitter == "some submitter"
      assert intake.notes == "some notes"
    end

    test "create_intake/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_intake(@invalid_attrs)
    end

    test "update_intake/2 with valid data updates the intake" do
      # Arrange - Create a new Intake
      intake = intake_fixture()

      # Arrange - Create some attributes to update
      update_attrs = %{
        occured_at: ~D[2024-06-24],
        price_at_intake: 456.7,
        quantity: 43,
        submitter: "some updated submitter",
        notes: "some updated notes"
      }

      # Manually convert to Decimal
      price_at_intake_as_decimal = Decimal.new("456.70")
      # Assert - The updated Intake contains values from update_attrs
      assert {:ok,
              %Intake{
                occured_at: ~D[2024-06-24],
                price_at_intake: price_at_intake_as_decimal,
                quantity: 43,
                submitter: "some updated submitter",
                notes: "some updated notes"
              }} = Inventory.update_intake(intake, update_attrs)
    end

    test "update_intake/2 with invalid data returns error changeset" do
      intake = intake_fixture()
      assert {:error, %Ecto.Changeset{}} = Inventory.update_intake(intake, @invalid_attrs)
      assert intake == Inventory.get_intake!(intake.id)
    end

    test "delete_intake/1 deletes the intake" do
      intake = intake_fixture()
      assert {:ok, %Intake{}} = Inventory.delete_intake(intake)
      assert_raise Ecto.NoResultsError, fn -> Inventory.get_intake!(intake.id) end
    end

    test "change_intake/1 returns a intake changeset" do
      intake = intake_fixture()
      assert %Ecto.Changeset{} = Inventory.change_intake(intake)
    end
  end

  describe "submitter_autocomplete" do
    @describetag card: "8688va5t6"

    @invalid_attrs %{name: nil}
    @un_normalized_submitter "  ralph nader  "
    @normalized_submitter "Ralph Nader"

    test "list_submitter_autocomplete/0 returns all submitter_autocomplete" do
      submitter_autocomplete = submitter_autocomplete_fixture()
      assert Inventory.list_submitter_autocomplete() == [submitter_autocomplete]
    end

    test "get_submitter_autocomplete!/1 returns the submitter_autocomplete with given id" do
      submitter_autocomplete = submitter_autocomplete_fixture()

      assert Inventory.get_submitter_autocomplete!(submitter_autocomplete.id) ==
               submitter_autocomplete
    end

    test "create_submitter_autocomplete/1 with valid data creates a submitter_autocomplete" do
      valid_attrs = %{name: "some name"}

      assert {:ok, %SubmitterAutocomplete{} = submitter_autocomplete} =
               Inventory.create_submitter_autocomplete(valid_attrs)

      # Name is Normalized by create function, so check against normalized string
      assert submitter_autocomplete.name == "Some Name"
    end

    test "create_submitter_autocomplete/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_submitter_autocomplete(@invalid_attrs)
    end

    test "create_submitter_autocomplete/1 normalizes input" do
      # Act
      {:ok, %SubmitterAutocomplete{name: name}} =
        Inventory.create_submitter_autocomplete(%{name: " Some other name  "})

      assert name == "Some Other Name"
    end

    test "create_submitter_autocomplete/1 does not create duplicates" do
      # Arrange
      equivalent_attrs = [
        %{name: "al gore"},
        %{name: "al gore  "},
        %{name: "  al gore"},
        %{name: "  al gore  "},
        %{name: "Al Gore"},
        %{name: "  Al Gore"},
        %{name: "Al Gore  "},
        %{name: "  Al Gore  "}
      ]

      # Act & Assert - Each attrs can be added
      for attrs <- equivalent_attrs do
        Inventory.create_submitter_autocomplete(attrs)
      end

      # Assert - Only the normalized version remains
      assert [%SubmitterAutocomplete{name: "Al Gore"}] = Inventory.list_submitter_autocomplete()
    end

    test "update_submitter_autocomplete/2 with valid data updates the submitter_autocomplete" do
      submitter_autocomplete = submitter_autocomplete_fixture()
      update_attrs = %{name: "Some Updated Name"}

      assert {:ok, %SubmitterAutocomplete{} = submitter_autocomplete} =
               Inventory.update_submitter_autocomplete(submitter_autocomplete, update_attrs)

      assert submitter_autocomplete.name == "Some Updated Name"
    end

    test "update_submitter_autocomplete/2 with invalid data returns error changeset" do
      submitter_autocomplete = submitter_autocomplete_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Inventory.update_submitter_autocomplete(submitter_autocomplete, @invalid_attrs)

      assert submitter_autocomplete ==
               Inventory.get_submitter_autocomplete!(submitter_autocomplete.id)
    end

    test "delete_submitter_autocomplete/1 deletes the submitter_autocomplete" do
      submitter_autocomplete = submitter_autocomplete_fixture()

      assert {:ok, %SubmitterAutocomplete{}} =
               Inventory.delete_submitter_autocomplete(submitter_autocomplete)

      assert_raise Ecto.NoResultsError, fn ->
        Inventory.get_submitter_autocomplete!(submitter_autocomplete.id)
      end
    end

    test "change_submitter_autocomplete/1 returns a submitter_autocomplete changeset" do
      submitter_autocomplete = submitter_autocomplete_fixture()
      assert %Ecto.Changeset{} = Inventory.change_submitter_autocomplete(submitter_autocomplete)
    end

    test "is created by creating an intake" do
      # Act
      %Intake{submitter: intake_submitter} =
        intake_fixture(%{submitter: @un_normalized_submitter})

      # Assert - Intake's submitter field is normalized
      assert intake_submitter == @normalized_submitter
      assert autocomplete_exists?(@normalized_submitter)
    end

    test "is created by updating an intake" do
      # Arrange
      updated_submitter = "  walter mondale  "
      updated_submitter_normalized = "Walter Mondale"
      intake = intake_fixture(%{submitter: @un_normalized_submitter})

      # Act - Update existing Intake with new submitter, which isn't in autocomplete yet
      {:ok, %Intake{submitter: intake_submitter}} =
        Inventory.update_intake(intake, %{submitter: updated_submitter})

      # Assert
      assert intake_submitter == updated_submitter_normalized
      assert autocomplete_exists?(updated_submitter_normalized)
    end

    test "is created by creating a disbursement" do
      # Act
      %Disbursement{submitter: disbursement_submitter} =
        disbursement_fixture(%{submitter: @un_normalized_submitter})

      # Assert
      assert disbursement_submitter == @normalized_submitter
      assert autocomplete_exists?(@normalized_submitter)
    end

    test "is created by updating a disbursement" do
      # Arrange
      updated_submitter = "  walter mondale  "
      updated_submitter_normalized = "Walter Mondale"
      disbursement = disbursement_fixture(%{submitter: @un_normalized_submitter})

      # Act - Update existing Intake with new submitter, which isn't in autocomplete yet
      {:ok, %Disbursement{submitter: disbursement_submitter}} =
        Inventory.update_disbursement(disbursement, %{submitter: updated_submitter})

      # Assert
      assert disbursement_submitter == updated_submitter_normalized
      assert autocomplete_exists?(updated_submitter_normalized)
    end

    test "is created by creating an item" do
    end

    test "is created by updating an item" do
    end

    test "is created by deleting an item" do
    end
  end

  describe "disbursement" do
    @invalid_attrs %{occured_at: nil, recipient: nil, submitter: nil}

    test "list_disbursement/0 returns all disbursement" do
      # Arrange - Create one Disbursement in the Database and keep a reference to it here
      disbursement =
        disbursement_fixture()

      # Arrange - Don't compare the contents of account or project associations
      from_database =
        Inventory.list_disbursement()
        |> Enum.map(fn d -> Ecto.reset_fields(d, [:account, :project]) end)

      # Arrange -  Don't compare the contents of account or project associations
      from_fixture =
        disbursement
        |> Ecto.reset_fields([:account, :project])

      # Assert - Database is a list with only one item
      assert from_database == [from_fixture]
    end

    test "get_disbursement!/1 returns the disbursement with given id" do
      # Act - Create a Disbursement
      disbursement_from_fixture =
        disbursement_fixture()
        |> Ecto.reset_fields([:project, :account])

      # Act - Try to fetch it from the database
      disbursement_from_database =
        Inventory.get_disbursement!(disbursement_from_fixture.id)
        |> Ecto.reset_fields([:project, :account])

      # Assert - that the database version is the same as the created version,
      # ignoring the association contents
      assert disbursement_from_database == disbursement_from_fixture
    end

    test "create_disbursement/1 with valid data creates a disbursement" do
      valid_attrs = %{
        occured_at: ~D[2024-06-24],
        recipient: "some recipient",
        submitter: "some submitter"
      }

      assert {:ok, %Disbursement{} = disbursement} = Inventory.create_disbursement(valid_attrs)
      assert disbursement.occured_at == ~D[2024-06-24]
      assert disbursement.recipient == "some recipient"
      assert disbursement.submitter == "some submitter"
    end

    test "create_disbursement/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_disbursement(@invalid_attrs)
    end

    test "update_disbursement/2 with valid data updates the disbursement" do
      disbursement = disbursement_fixture()

      update_attrs = %{
        occured_at: ~D[2024-06-25],
        recipient: "some updated recipient",
        submitter: "some updated submitter"
      }

      assert {:ok,
              %Disbursement{
                occured_at: ~D[2024-06-25],
                recipient: "some updated recipient",
                submitter: "some updated submitter"
              }} =
               Inventory.update_disbursement(disbursement, update_attrs)
    end

    test "update_disbursement/2 with invalid data returns error changeset" do
      disbursement =
        disbursement_fixture()
        |> Ecto.reset_fields([:project, :account])

      assert {:error, %Ecto.Changeset{}} =
               Inventory.update_disbursement(disbursement, @invalid_attrs)

      # Don't compare the contents of associations :project & :account
      assert disbursement ==
               Inventory.get_disbursement!(disbursement.id)
               |> Ecto.reset_fields([:project, :account])
    end

    test "delete_disbursement/1 deletes the disbursement" do
      disbursement = disbursement_fixture()
      assert {:ok, %Disbursement{}} = Inventory.delete_disbursement(disbursement)
      assert_raise Ecto.NoResultsError, fn -> Inventory.get_disbursement!(disbursement.id) end
    end

    test "change_disbursement/1 returns a disbursement changeset" do
      disbursement = disbursement_fixture()
      assert %Ecto.Changeset{} = Inventory.change_disbursement(disbursement)
    end
  end

  describe "item_history" do
    @invalid_attrs %{
      action: nil,
      field_name: nil,
      value_before: nil,
      value_after: nil,
      submitter: nil,
      occured_at: nil
    }

    test "list_item_history/0 returns all item_history" do
      item_history = item_history_fixture()
      assert Inventory.list_item_history() == [item_history]
    end

    test "get_item_history!/1 returns the item_history with given id" do
      item_history = item_history_fixture()
      assert Inventory.get_item_history!(item_history.id) == item_history
    end

    @tag card: "86890wnae"
    test "create_item_history/1 with valid data creates a item_history" do
      valid_attrs = %{
        action: "updated",
        field_name: "price",
        value_before: "some value_before",
        value_after: "some value_after",
        submitter: "some submitter",
        occured_at: ~U[2024-07-14 18:46:00Z]
      }

      assert {:ok, %ItemHistory{} = item_history} = Inventory.create_item_history(valid_attrs)
      assert item_history.action == "updated"
      assert item_history.field_name == "price"
      assert item_history.value_before == "some value_before"
      assert item_history.value_after == "some value_after"
      assert item_history.submitter == "some submitter"
      assert item_history.occured_at == ~U[2024-07-14 18:46:00Z]
    end

    @tag card: "86890wnae"
    test "create_item_history/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_item_history(@invalid_attrs)
    end

    @tag card: "86890wnae"
    test "update_item_history/2 with valid data updates the item_history" do
      item_history = item_history_fixture()

      update_attrs = %{
        action: "deleted",
        submitter: "some updated submitter",
        occured_at: ~U[2024-07-15 18:46:00Z]
      }

      assert {:ok, %ItemHistory{} = item_history} =
               Inventory.update_item_history(item_history, update_attrs)

      assert item_history.action == "deleted"
      assert item_history.submitter == "some updated submitter"
      assert item_history.occured_at == ~U[2024-07-15 18:46:00Z]
    end

    @tag card: "86890wnae"
    test "update_item_history/2 with invalid data returns error changeset" do
      item_history = item_history_fixture()

      assert {:error, %Ecto.Changeset{}} =
               Inventory.update_item_history(item_history, @invalid_attrs)

      assert item_history == Inventory.get_item_history!(item_history.id)
    end

    test "delete_item_history/1 deletes the item_history" do
      item_history = item_history_fixture()
      assert {:ok, %ItemHistory{}} = Inventory.delete_item_history(item_history)
      assert_raise Ecto.NoResultsError, fn -> Inventory.get_item_history!(item_history.id) end
    end

    @tag card: "86890wnae"
    test "change_item_history/1 returns a item_history changeset" do
      item_history = item_history_fixture()
      assert %Ecto.Changeset{} = Inventory.change_item_history(item_history)
    end
  end

  defp autocomplete_exists?(submitter) do
    Inventory.list_submitter_autocomplete()
    |> Enum.member?(submitter)
  end

  describe "disbursed_item" do
    alias InventoryManagement.Inventory.DisbursedItem

    import InventoryManagement.InventoryFixtures

    @invalid_attrs %{quantity: nil, price_at_disbursement: nil}

    test "list_disbursed_item/0 returns all disbursed_item" do
      disbursed_item = disbursed_item_fixture()
      assert Inventory.list_disbursed_item() == [disbursed_item]
    end

    test "get_disbursed_item!/1 returns the disbursed_item with given id" do
      disbursed_item = disbursed_item_fixture()
      assert Inventory.get_disbursed_item!(disbursed_item.id) == disbursed_item
    end

    test "create_disbursed_item/1 with valid data creates a disbursed_item" do
      valid_attrs = %{quantity: 42, price_at_disbursement: "120.5"}

      assert {:ok, %DisbursedItem{} = disbursed_item} = Inventory.create_disbursed_item(valid_attrs)
      assert disbursed_item.quantity == 42
      assert disbursed_item.price_at_disbursement == Decimal.new("120.5")
    end

    test "create_disbursed_item/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Inventory.create_disbursed_item(@invalid_attrs)
    end

    test "update_disbursed_item/2 with valid data updates the disbursed_item" do
      disbursed_item = disbursed_item_fixture()
      update_attrs = %{quantity: 43, price_at_disbursement: "456.7"}

      assert {:ok, %DisbursedItem{} = disbursed_item} = Inventory.update_disbursed_item(disbursed_item, update_attrs)
      assert disbursed_item.quantity == 43
      assert disbursed_item.price_at_disbursement == Decimal.new("456.7")
    end

    test "update_disbursed_item/2 with invalid data returns error changeset" do
      disbursed_item = disbursed_item_fixture()
      assert {:error, %Ecto.Changeset{}} = Inventory.update_disbursed_item(disbursed_item, @invalid_attrs)
      assert disbursed_item == Inventory.get_disbursed_item!(disbursed_item.id)
    end

    test "delete_disbursed_item/1 deletes the disbursed_item" do
      disbursed_item = disbursed_item_fixture()
      assert {:ok, %DisbursedItem{}} = Inventory.delete_disbursed_item(disbursed_item)
      assert_raise Ecto.NoResultsError, fn -> Inventory.get_disbursed_item!(disbursed_item.id) end
    end

    test "change_disbursed_item/1 returns a disbursed_item changeset" do
      disbursed_item = disbursed_item_fixture()
      assert %Ecto.Changeset{} = Inventory.change_disbursed_item(disbursed_item)
    end
  end
end
