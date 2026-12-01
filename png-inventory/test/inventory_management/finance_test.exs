defmodule InventoryManagement.FinanceTest do
  use InventoryManagement.DataCase

  alias InventoryManagement.Finance

  describe "project" do
    alias InventoryManagement.Finance.Project

    import InventoryManagement.FinanceFixtures

    @invalid_attrs %{name: nil, project_id: nil}

    @tag card: "8688xfkn6"
    test "list_project/0 returns all project" do
      project = project_fixture()
      assert Finance.list_project() == [project]
    end

    test "get_project!/1 returns the project with given id" do
      project = project_fixture()
      assert Finance.get_project!(project.id) == project
    end

    @tag card: "8688xfkn6"
    test "create_project/1 with valid data creates a project" do
      valid_attrs = %{name: "some name", project_id: "some project_id"}

      assert {:ok, %Project{} = project} = Finance.create_project(valid_attrs)
      assert project.name == "some name"
      assert project.project_id == "some project_id"
    end

    @tag card: "8688xfkn6"
    test "create_project/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Finance.create_project(@invalid_attrs)
    end

    test "update_project/2 with valid data updates the project" do
      project = project_fixture()
      update_attrs = %{name: "some updated name", project_id: "some updated project_id"}

      assert {:ok, %Project{} = project} = Finance.update_project(project, update_attrs)
      assert project.name == "some updated name"
      assert project.project_id == "some updated project_id"
    end

    test "update_project/2 with invalid data returns error changeset" do
      project = project_fixture()
      assert {:error, %Ecto.Changeset{}} = Finance.update_project(project, @invalid_attrs)
      assert project == Finance.get_project!(project.id)
    end

    test "delete_project/1 deletes the project" do
      project = project_fixture()
      assert {:ok, %Project{}} = Finance.delete_project(project)
      assert_raise Ecto.NoResultsError, fn -> Finance.get_project!(project.id) end
    end

    test "change_project/1 returns a project changeset" do
      project = project_fixture()
      assert %Ecto.Changeset{} = Finance.change_project(project)
    end
  end

  describe "account" do
    alias InventoryManagement.Finance.Account

    import InventoryManagement.FinanceFixtures

    @invalid_attrs %{name: nil, account_id: nil}

    @tag card: "8688xfkn6"
    test "list_account/0 returns all account" do
      account = account_fixture()
      assert Finance.list_account() == [account]
    end

    test "get_account!/1 returns the account with given id" do
      account = account_fixture()
      assert Finance.get_account!(account.id) == account
    end

    @tag card: "8688xfkn6"
    test "create_account/1 with valid data creates a account" do
      valid_attrs = %{name: "some name", account_id: "some account_id"}

      assert {:ok, %Account{} = account} = Finance.create_account(valid_attrs)
      assert account.name == "some name"
      assert account.account_id == "some account_id"
    end

    @tag card: "8688xfkn6"
    test "create_account/1 with invalid data returns error changeset" do
      assert {:error, %Ecto.Changeset{}} = Finance.create_account(@invalid_attrs)
    end

    test "update_account/2 with valid data updates the account" do
      account = account_fixture()
      update_attrs = %{name: "some updated name", account_id: "some updated account_id"}

      assert {:ok, %Account{} = account} = Finance.update_account(account, update_attrs)
      assert account.name == "some updated name"
      assert account.account_id == "some updated account_id"
    end

    test "update_account/2 with invalid data returns error changeset" do
      account = account_fixture()
      assert {:error, %Ecto.Changeset{}} = Finance.update_account(account, @invalid_attrs)
      assert account == Finance.get_account!(account.id)
    end

    test "delete_account/1 deletes the account" do
      account = account_fixture()
      assert {:ok, %Account{}} = Finance.delete_account(account)
      assert_raise Ecto.NoResultsError, fn -> Finance.get_account!(account.id) end
    end

    test "change_account/1 returns a account changeset" do
      account = account_fixture()
      assert %Ecto.Changeset{} = Finance.change_account(account)
    end
  end
end
