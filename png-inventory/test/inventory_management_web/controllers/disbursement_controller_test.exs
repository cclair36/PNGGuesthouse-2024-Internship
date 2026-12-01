defmodule InventoryManagementWeb.DisbursementControllerTest do
  use InventoryManagementWeb.ConnCase

  import InventoryManagement.InventoryFixtures
  import InventoryManagement.FinanceFixtures
  import InventoryManagement.TestUtilities

  alias InventoryManagement.Inventory
  alias InventoryManagement.Finance.{Project, Account}

  @update_attrs %{
    occured_at: ~D[2024-06-25],
    recipient: "some updated recipient",
    submitter: "some updated submitter"
  }
  @invalid_attrs %{occured_at: nil, recipient: nil, submitter: nil}

  describe "index" do
    test "lists all disbursement", %{conn: conn} do
      conn = get(conn, ~p"/disbursement")
      assert html_response(conn, 200) =~ "Listing Disbursement"
    end
  end

  describe "new disbursement" do
    test "renders form", %{conn: conn} do
      conn = get(conn, ~p"/disbursement/new")
      assert html_response(conn, 200) =~ "New Disbursement"
    end

    @tag card: "8688vcncx"
    test "contains all item names", %{conn: conn} do
      conn = get(conn, ~p"/disbursement/new")
      response = html_response(conn, 200)

      assert contains_all_item_names(response)
    end
  end

  describe "create disbursement" do
    test "redirects to show when data is valid", %{conn: conn} do
      %{create_attrs: create_attrs} = create_attrs()

      conn = post(conn, ~p"/disbursement", disbursement: create_attrs)

      # Assert - Redirected to Disbursement Show view
      assert %{id: id} = redirected_params(conn)
      assert redirected_to(conn) == ~p"/disbursement/#{id}"

      conn = get(conn, ~p"/disbursement/#{id}")
      response = html_response(conn, 200)

      # Assert - Show View contains data provided in form
      assert response =~ "Disbursement #{id}"

      # Assert - Human-Readable attrs are present on the page
      human_readable_attrs =
        create_attrs
        |> Enum.reject(fn {field, _value} -> field == :project_id or field == :account_id end)
        |> Enum.into(%{})

      for {_field, value} <- human_readable_attrs do
        assert response =~ to_string(value)
      end
    end

    test "renders errors when data is invalid", %{conn: conn} do
      conn = post(conn, ~p"/disbursement", disbursement: @invalid_attrs)
      response = html_response(conn, 200)
      assert response =~ "New Disbursement"
      assert response =~ ~r/errors/
    end
  end

  describe "edit disbursement" do
    setup [:create_disbursement]

    test "renders form for editing chosen disbursement", %{conn: conn, disbursement: disbursement} do
      conn = get(conn, ~p"/disbursement/#{disbursement}/edit")
      assert html_response(conn, 200) =~ "Edit Disbursement"
    end

    @tag card: "8688vcncx"
    test "contains all item names", %{conn: conn, disbursement: disbursement} do
      conn = get(conn, ~p"/disbursement/#{disbursement}/edit")
      response = html_response(conn, 200)

      assert contains_all_item_names(response)
    end
  end

  describe "update disbursement" do
    setup [:create_disbursement]

    test "redirects when data is valid", %{conn: conn, disbursement: disbursement} do
      conn = put(conn, ~p"/disbursement/#{disbursement}", disbursement: @update_attrs)
      assert redirected_to(conn) == ~p"/disbursement/#{disbursement}"

      conn = get(conn, ~p"/disbursement/#{disbursement}")
      assert html_response(conn, 200) =~ "some updated recipient"
    end

    test "renders errors when data is invalid", %{conn: conn, disbursement: disbursement} do
      conn = put(conn, ~p"/disbursement/#{disbursement}", disbursement: @invalid_attrs)
      assert html_response(conn, 200) =~ "Edit Disbursement"
    end
  end

  describe "delete disbursement" do
    setup [:create_disbursement]

    test "deletes chosen disbursement", %{conn: conn, disbursement: disbursement} do
      conn = delete(conn, ~p"/disbursement/#{disbursement}")
      assert redirected_to(conn) == ~p"/disbursement"

      assert_error_sent(404, fn ->
        get(conn, ~p"/disbursement/#{disbursement}")
      end)
    end
  end

  defp create_disbursement(_) do
    disbursement = disbursement_fixture()
    %{disbursement: disbursement}
  end

  defp create_attrs(), do: create_attrs(nil)

  defp create_attrs(_) do
    %Project{id: project_id} = project_fixture()
    %Account{id: account_id} = account_fixture()

    create_attrs = %{
      occured_at: ~D[2024-06-24],
      recipient: "some recipient",
      submitter: "some submitter",
      project_id: project_id,
      account_id: account_id
    }

    %{create_attrs: create_attrs}
  end
end
