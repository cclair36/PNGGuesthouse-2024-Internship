defmodule InventoryManagementWeb.PageControllerTest do
  use InventoryManagementWeb.ConnCase

  @tag card: "8688va0c8"
  describe "homepage" do
    test "contains links", %{conn: conn} do
      conn = get(conn, ~p"/")
      response = html_response(conn, 200)

      # Contains links to create new Intake & new Disbursement
      response =~ ~r/href=\"\/intake\/new\"/
      response =~ ~r/href=\"\/disbursement\/new\"/
    end
  end
end
