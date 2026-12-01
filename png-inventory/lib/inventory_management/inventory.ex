defmodule InventoryManagement.Inventory do
  @moduledoc """
  The Inventory context.
  """

  import Ecto.Query, warn: false
  alias InventoryManagement.Inventory
  alias InventoryManagement.Inventory.DisbursedItem
  alias InventoryManagement.Repo

  alias InventoryManagement.Inventory.Item
  use Timex

  @doc """
  Returns the list of item.

  ## Examples

      iex> list_item()
      [%Item{}, ...]

  """
  def list_item(options \\ []) do
    query =
      if !Keyword.get(options, :include_deleted, false) do
        from i in Item, where: is_nil(i.deleted_at), select: i
      else
        from i in Item, select: i
      end

    InventoryManagement.Repo.all(query)
  end

  @doc """
  Gets a single item.

  Raises `Ecto.NoResultsError` if the Item does not exist.

  ## Examples

      iex> get_item!(123)
      %Item{}

      iex> get_item!(456)
      ** (Ecto.NoResultsError)

  """
  def get_item!(id), do: Repo.get!(Item, id)

  @doc """
  Creates a item.

  ## Examples

      iex> create_item(%{field: value})
      {:ok, %Item{}}

      iex> create_item(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_item(attrs \\ %{}) do
    %Item{}
    |> Item.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a item.

  ## Examples

      iex> update_item(item, %{field: new_value})
      {:ok, %Item{}}

      iex> update_item(item, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_item(%Item{} = item, attrs) do
    item
    |> Item.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a item.

  ## Examples

      iex> delete_item(item)
      {:ok, %Item{}}

      iex> delete_item(item)
      {:error, %Ecto.Changeset{}}

  """
  def delete_item(%Item{} = item) do
    Repo.delete(item)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item changes.

  ## Examples

      iex> change_item(item)
      %Ecto.Changeset{data: %Item{}}

  """
  def change_item(%Item{} = item, attrs \\ %{}) do
    Item.changeset(item, attrs)
  end

  alias InventoryManagement.Inventory.Intake

  @doc """
  Returns the list of intake.

  ## Examples

      iex> list_intake()
      [%Intake{}, ...]

  """
  def list_intake do
    p = Repo.all(Intake)
    p2 = Enum.sort_by(p, & &1.occured_at, {:desc, Date})
    Repo.preload(p2, :item)
  end

  @doc """
  Gets a single intake.

  Raises `Ecto.NoResultsError` if the Intake does not exist.

  ## Examples

      iex> get_intake!(123)
      %Intake{}

      iex> get_intake!(456)
      ** (Ecto.NoResultsError)

  """
  def get_intake!(id) do
    p = Repo.get!(Intake, id)
    Repo.preload(p, :item)
  end

  @doc """
  Creates a intake.

  ## Examples

      iex> create_intake(%{field: value})
      {:ok, %Intake{}}

      iex> create_intake(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_intake(attrs \\ %{}) do
    %Intake{}
    |> Intake.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a intake.

  ## Examples

      iex> update_intake(intake, %{field: new_value})
      {:ok, %Intake{}}

      iex> update_intake(intake, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_intake(%Intake{} = intake, attrs) do
    intake
    |> Intake.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a intake.

  ## Examples

      iex> delete_intake(intake)
      {:ok, %Intake{}}

      iex> delete_intake(intake)
      {:error, %Ecto.Changeset{}}

  """
  def delete_intake(%Intake{} = intake) do
    Repo.delete(intake)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking intake changes.

  ## Examples

      iex> change_intake(intake)
      %Ecto.Changeset{data: %Intake{}}

  """
  def change_intake(%Intake{} = intake, attrs \\ %{}) do
    Intake.changeset(intake, attrs)
  end

  alias InventoryManagement.Inventory.SubmitterAutocomplete

  @doc """
  Returns the list of submitter_autocomplete.

  ## Examples

      iex> list_submitter_autocomplete()
      [%SubmitterAutocomplete{}, ...]

  """
  def list_submitter_autocomplete do
    Repo.all(SubmitterAutocomplete)
  end

  @doc """
  Gets a single submitter_autocomplete.

  Raises `Ecto.NoResultsError` if the Submitter autocomplete does not exist.

  ## Examples

      iex> get_submitter_autocomplete!(123)
      %SubmitterAutocomplete{}

      iex> get_submitter_autocomplete!(456)
      ** (Ecto.NoResultsError)

  """
  def get_submitter_autocomplete!(id), do: Repo.get!(SubmitterAutocomplete, id)

  @doc """
  Creates a submitter_autocomplete.

  ## Examples

      iex> create_submitter_autocomplete(%{field: value})
      {:ok, %SubmitterAutocomplete{}}

      iex> create_submitter_autocomplete(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_submitter_autocomplete(attrs \\ %{}) do
    %SubmitterAutocomplete{}
    |> SubmitterAutocomplete.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a submitter_autocomplete.

  ## Examples

      iex> update_submitter_autocomplete(submitter_autocomplete, %{field: new_value})
      {:ok, %SubmitterAutocomplete{}}

      iex> update_submitter_autocomplete(submitter_autocomplete, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_submitter_autocomplete(%SubmitterAutocomplete{} = submitter_autocomplete, attrs) do
    submitter_autocomplete
    |> SubmitterAutocomplete.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a submitter_autocomplete.

  ## Examples

      iex> delete_submitter_autocomplete(submitter_autocomplete)
      {:ok, %SubmitterAutocomplete{}}

      iex> delete_submitter_autocomplete(submitter_autocomplete)
      {:error, %Ecto.Changeset{}}

  """
  def delete_submitter_autocomplete(%SubmitterAutocomplete{} = submitter_autocomplete) do
    Repo.delete(submitter_autocomplete)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking submitter_autocomplete changes.

  ## Examples

      iex> change_submitter_autocomplete(submitter_autocomplete)
      %Ecto.Changeset{data: %SubmitterAutocomplete{}}

  """
  def change_submitter_autocomplete(
        %SubmitterAutocomplete{} = submitter_autocomplete,
        attrs \\ %{}
      ) do
    SubmitterAutocomplete.changeset(submitter_autocomplete, attrs)
  end

  alias InventoryManagement.Inventory.Disbursement

  @doc """
  Returns the list of disbursement.

  ## Examples

      iex> list_disbursement()
      [%Disbursement{}, ...]

  """
  def list_disbursement do
    p = Repo.all(Disbursement)
    p2 = Enum.sort_by(p, & &1.occured_at, {:desc, Date})
    Repo.preload(p2, [:account, :project])
  end

  @doc """
  Gets a single disbursement.

  Raises `Ecto.NoResultsError` if the Disbursement does not exist.

  ## Examples

      iex> get_disbursement!(123)
      %Disbursement{}

      iex> get_disbursement!(456)
      ** (Ecto.NoResultsError)

  """
  def get_disbursement!(id) do
    Disbursement
    |> Repo.get!(id)
    |> Repo.preload([:account, :project, :items, :disbursed_items])
  end

  @doc """
  Creates a disbursement.

  ## Examples

      iex> create_disbursement(%{field: value})
      {:ok, %Disbursement{}}

      iex> create_disbursement(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_disbursement(attrs \\ %{}) do
    disbursement = change_disbursement(%Disbursement{}, attrs)

    # Create the Disbursement and decrement Item quantities in a single transaction
    try do
      disbursement
      |> Ecto.Changeset.get_field(:disbursed_items, [])
      |> Repo.preload(:item)
      |> Enum.map(fn disbursed_item ->
        reduce_item_quantity(disbursed_item)
      end)
      |> Enum.reduce(Ecto.Multi.new(), &Ecto.Multi.append/2)
      |> Ecto.Multi.insert(:disbursement, disbursement)
      |> Repo.transaction()
      |> case do
        {:ok, %{disbursement: disbursement}} -> {:ok, disbursement}
        {:error, :disbursement, changeset, _} -> {:error, changeset}
        {:error, :item_quantity, changeset, _} -> {:error, changeset}
      end

      # It seems wrong to need to manually convert check constraint errors into
      # Changeset errors. Maybe there is another way?
    rescue
      err in Postgrex.Error ->
        case err do
          # Convert item quantity insufficiency into a Changeset error
          %{postgres: %{code: :check_violation, constraint: "quantity_must_not_be_negative"}} ->
            {:error,
             Ecto.Changeset.add_error(
               disbursement,
               :quantity_insufficient,
               "Not not enough stock in the inventory"
             )}

          # Re-raise unexpected errors
          _ ->
            raise err
        end
    end
  end

  # Query to decrement item `quantity` by `adjustment`. Positive values of `quantity`
  # decrease the item quantity value.
  defp reduce_item_quantity(%DisbursedItem{
         quantity: quantity,
         item: %Item{id: item_id, name: item_name}
       }) do
    Ecto.Multi.update_all(
      Ecto.Multi.new(),
      {:item_quantity, item_name},
      from(i in Item, where: i.id == ^item_id),
      inc: [quantity: -quantity],
      set: [updated_at: DateTime.utc_now()]
    )
  end

  @doc """
  Updates a disbursement.

  ## Examples

      iex> update_disbursement(disbursement, %{field: new_value})
      {:ok, %Disbursement{}}

      iex> update_disbursement(disbursement, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_disbursement(%Disbursement{} = disbursement, attrs) do
    disbursement
    |> change_disbursement(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a disbursement.

  ## Examples

      iex> delete_disbursement(disbursement)
      {:ok, %Disbursement{}}

      iex> delete_disbursement(disbursement)
      {:error, %Ecto.Changeset{}}

  """
  def delete_disbursement(%Disbursement{} = disbursement) do
    Repo.delete(disbursement)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking disbursement changes.

  ## Examples

      iex> change_disbursement(disbursement)
      %Ecto.Changeset{data: %Disbursement{}}

  """
  def change_disbursement(%Disbursement{} = disbursement, attrs \\ %{}) do
    disbursed_items_and_quantity =
      attrs["disbursed_items"]
      |> Enum.flat_map(fn {id, payload} ->
        case Integer.parse(id) do
          {int, _rem} ->
            [{int, payload}]

          # If integer cannot be parsed, remove the list element and log the failure
          :error ->
            IO.inspect(
              "Could not select Item with because it could not be parsed into the expected id format of integer: #{id}"
            )

            []
        end
      end)
      |> Enum.filter(fn {_id, payload} -> Map.get(payload, "quantity", "") != "" end)
      |> create_disbursed_items()

    disbursement
    |> Repo.preload([:disbursed_items, :items])
    |> Disbursement.changeset(attrs)
    |> Ecto.Changeset.put_assoc(:disbursed_items, disbursed_items_and_quantity)
  end

  # Convenience function to gather Items by id, with a possible empty input
  defp create_disbursed_items([]), do: []

  defp create_disbursed_items(items) do
    Enum.flat_map(items, fn {id, payload} ->
      case payload do
        %{"quantity" => quantity} -> [create_disbursed_item_from_item_id(id, quantity)]
        _ -> []
      end
    end)
  end

  defp create_disbursed_item_from_item_id(item_id, quantity) do
    %Item{id: id, price: item_price} = Inventory.get_item!(item_id)
    {quantity_int, _remainder} = Integer.parse(quantity)
    %DisbursedItem{item_id: id, price_at_disbursement: item_price, quantity: quantity_int}
  end

  alias InventoryManagement.Inventory.ItemHistory

  @doc """
  Returns the list of item_history.

  ## Examples

      iex> list_item_history()
      [%ItemHistory{}, ...]

  """
  def list_item_history do
    Repo.all(ItemHistory)
  end

  @doc """
  Gets a single item_history.

  Raises `Ecto.NoResultsError` if the Item history ex does not exist.

  ## Examples

      iex> get_item_history!(123)
      %ItemHistory{}

      iex> get_item_history!(456)
      ** (Ecto.NoResultsError)

  """
  def get_item_history!(id), do: Repo.get!(ItemHistory, id)

  @doc """
  Creates a item_history.

  ## Examples

      iex> create_item_history(%{field: value})
      {:ok, %ItemHistory{}}

      iex> create_item_history(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_item_history(attrs \\ %{}) do
    create_submitter_autocomplete(%{name: Map.get(attrs, :submitter, %{})})

    %ItemHistory{}
    |> ItemHistory.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a item_history.

  ## Examples

      iex> update_item_history(item_history, %{field: new_value})
      {:ok, %ItemHistory{}}

      iex> update_item_history(item_history, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_item_history(%ItemHistory{} = item_history, attrs) do
    item_history
    |> ItemHistory.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a item_history.

  ## Examples

      iex> delete_item_history(item_history)
      {:ok, %ItemHistory{}}

      iex> delete_item_history(item_history)
      {:error, %Ecto.Changeset{}}

  """
  def delete_item_history(%ItemHistory{} = item_history) do
    Repo.delete(item_history)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking item_history changes.

  ## Examples

      iex> change_item_history(item_history)
      %Ecto.Changeset{data: %ItemHistory{}}

  """
  def change_item_history(%ItemHistory{} = item_history, attrs \\ %{}) do
    ItemHistory.changeset(item_history, attrs)
  end

  def intake_history_join do
    # chatgpt helped with this.

    # Subquery for Intake
    intake_query =
      from i in Intake,
        join: t in Item,
        on: i.item_id == t.id,
        select: %{
          id: i.id,
          name: t.name,
          occured_at: i.occured_at,
          submitter: i.submitter,
          source: "intake",
          item_id: t.id,
          quantity: i.quantity,
          price: i.price_at_intake,
          inserted: i.inserted_at
        }

    # Subquery for ItemHistory with date truncation
    item_history_query =
      from h in ItemHistory,
        join: m in Item,
        on: h.item_id == m.id,
        select: %{
          id: h.id,
          item_name: m.name,
          # Just the date of the DateTime. Gets transformed downstream. Used to group events.
          # help from gpt
          occured_at:
            type(
              fragment(
                "date_trunc('day', (? AT TIME ZONE 'utc' AT TIME ZONE 'Pacific/Port_Moresby'))",
                h.occured_at
              ),
              :date
            ),
          # Just the time of the DateTime. Not transformed or used for grouping.
          time_at:
            fragment(
              "to_char((? AT TIME ZONE 'utc' AT TIME ZONE 'Pacific/Port_Moresby'), 'HH24:MI:SS')",
              h.occured_at
            ),
          submitter: h.submitter,
          field_name: h.field_name,
          value_before: h.value_before,
          value_after: h.value_after,
          source: "item_history",
          item: h.item_id,
          action: h.action,
          inserted: h.inserted_at
        }

    # Subquery for Disbursement
    disbursement_query =
      from d in Disbursement,
        join: i in assoc(d, :disbursed_items),
        # preload: [disbursed_items: i],
        group_by: d.id,
        select: %{
          # Disbursement fields for Activity Log
          id: d.id,
          occured_at: d.occured_at,
          submitter: d.submitter,
          project_id: d.project_id,
          account_id: d.account_id,
          inserted: d.inserted_at,
          recipient: d.recipient,
          # Aggregated data for Activity Log
          disbursed_item_count: fragment("COUNT(?)", i.id),
          # Label to discriminate among activity item types
          source: "disbursement"
        }

    # Fetch Intakes with source label
    intakes = Repo.all(intake_query)

    # Fetch Item History with source label and time zone conversion
    item_history =
      Repo.all(item_history_query)
      |> Enum.sort_by(& &1.time_at, :desc)

    # Fetch Disbursements with source label and DisbursedItem count
    disbursements = Repo.all(disbursement_query)

    # Combined activity list of Intakes, Disbursements, and ItemHistory
    intakes ++ item_history ++ disbursements
  end

  alias InventoryManagement.Inventory.DisbursedItem

  @doc """
  Returns the list of disbursed_item.

  ## Examples

      iex> list_disbursed_item()
      [%DisbursedItem{}, ...]

  """
  def list_disbursed_item do
    Repo.all(DisbursedItem)
  end

  @doc """
  Gets a single disbursed_item.

  Raises `Ecto.NoResultsError` if the Disbursed item does not exist.

  ## Examples

      iex> get_disbursed_item!(123)
      %DisbursedItem{}

      iex> get_disbursed_item!(456)
      ** (Ecto.NoResultsError)

  """
  def get_disbursed_item!(id), do: Repo.get!(DisbursedItem, id)

  @doc """
  Creates a disbursed_item.

  ## Examples

      iex> create_disbursed_item(%{field: value})
      {:ok, %DisbursedItem{}}

      iex> create_disbursed_item(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_disbursed_item(attrs \\ %{}) do
    %DisbursedItem{}
    |> DisbursedItem.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Updates a disbursed_item.

  ## Examples

      iex> update_disbursed_item(disbursed_item, %{field: new_value})
      {:ok, %DisbursedItem{}}

      iex> update_disbursed_item(disbursed_item, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_disbursed_item(%DisbursedItem{} = disbursed_item, attrs) do
    disbursed_item
    |> DisbursedItem.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deletes a disbursed_item.

  ## Examples

      iex> delete_disbursed_item(disbursed_item)
      {:ok, %DisbursedItem{}}

      iex> delete_disbursed_item(disbursed_item)
      {:error, %Ecto.Changeset{}}

  """
  def delete_disbursed_item(%DisbursedItem{} = disbursed_item) do
    Repo.delete(disbursed_item)
  end

  @doc """
  Returns an `%Ecto.Changeset{}` for tracking disbursed_item changes.

  ## Examples

      iex> change_disbursed_item(disbursed_item)
      %Ecto.Changeset{data: %DisbursedItem{}}

  """
  def change_disbursed_item(%DisbursedItem{} = disbursed_item, attrs \\ %{}) do
    DisbursedItem.changeset(disbursed_item, attrs)
  end

  def finance_report(selected_date \\ Timex.now()) do
    selected_date = Timex.format!(selected_date, "{YYYY}-{0M}-{0D}") |> Date.from_iso8601!()

    query =
      from d in Disbursement,
        inner_join: di in assoc(d, :disbursed_items),
        where:
          fragment("date_trunc('month', ?::date)", d.occured_at) ==
            fragment("date_trunc('month', ?::date)", ^selected_date) and
            fragment("date_trunc('year', ?::date)", d.occured_at) ==
              fragment("date_trunc('year', ?::date)", ^selected_date),
        group_by: [d.project_id, d.account_id, d.recipient],
        select: %{
          project: d.project_id,
          account: d.account_id,
          recipients: d.recipient,
          total: sum(di.price_at_disbursement * di.quantity)
        }

    grouped_query =
      Repo.all(query)
      |> Enum.group_by(&{&1.project, &1.account})

    final_query =
      for {{proj, account}, items} <- grouped_query do
        tot = Enum.reduce(items, Decimal.new("0.00"), fn x, acc -> Decimal.add(x.total, acc) end)
        recipients = Enum.reduce(items, "", fn x, acc -> acc <> x.recipients <> ", " end)
        recipients = String.trim(recipients, ", ")
        [total: tot, project: Map.get(InventoryManagement.Finance.get_project!(proj), :name), account: Map.get(InventoryManagement.Finance.get_account!(account), :name), recipients: recipients]
      end

    final_query
  end

end
