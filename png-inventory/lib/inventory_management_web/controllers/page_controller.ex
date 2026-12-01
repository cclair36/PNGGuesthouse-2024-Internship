defmodule InventoryManagementWeb.PageController do
  use InventoryManagementWeb, :controller

  alias InventoryManagement.Inventory

  def home(conn, _params) do
    render(conn, :home, layout: false)
  end

  def intake_options(conn, _params) do
    render(conn, :intake_opts, layout: false)
  end

  def report(conn, _params) do
    finance_rep = Inventory.finance_report()
    changeset= InventoryManagement.Submitmonth.changeset(%{})
    month = Timex.month_name(Timex.now().month)
    year = String.slice(to_string(Timex.now()), 0..3)
    render(conn, :report, finance_report: finance_rep, changeset: changeset, month_year: month <> " " <> year)
  end

def create(conn, %{"submitmonth" => month_param}) do
  if month_param["month"] == "" do
    conn
        |> put_flash(:error, "Please enter a valid month/year.")
        |> redirect(to: ~p"/report")
  else
  date = Map.update!(month_param, "month", fn x -> x <> "-01" end)
  date2 = Kernel.elem(Date.from_iso8601(date["month"]), 1)
    finance_rep = Inventory.finance_report(Kernel.elem(Date.from_iso8601(date["month"]), 1))
    changeset= InventoryManagement.Submitmonth.changeset(%{})
  month_value = date2.month |> Timex.month_name()
  year = String.slice(date["month"], 0..3)
    render(conn, :report, changeset: changeset, finance_report: finance_rep, month_year: month_value <> " " <> year)
  end
end
  def activity(conn, _params) do
    activity_log = Inventory.intake_history_join()

    grouped_by_date =
      activity_log
      |> Enum.group_by(& &1.occured_at)
      |> Enum.sort_by(fn {date, _} -> date end, {:desc, Date})

    grouped_by_source =
      activity_log
      |> Enum.group_by(& &1.source)
      # |> sort_each_day
      |> format_source_names()

      #cannot use sort_each_day in the above call - ends up grouping by name rather than source
    IO.inspect(grouped_by_source)

    sorted_by_insert = sort_each_day(grouped_by_date)

    # add disbursement later
    activity_list_with_items =
      activity_log
      |> Enum.filter(fn x -> x.source == "intake" or x.source == "item_history" end)

    items = InventoryManagement.Inventory.list_item(include_deleted: true)

    updated_activity_list_with_items =
      for item <- activity_list_with_items do
        if !Map.has_key?(item, :name) do
          # item.item is represented in the form of an id
          id = item.item
          # Match item data by its id
          matching_item = Enum.find(items, fn struct -> struct.id == id end)

          if(matching_item) do
            Map.put(item, :name, matching_item.name)
          else
            Map.put(item, :name, "Unknown Item")
          end
        else
          item
        end
      end

    grouped_by_item = updated_activity_list_with_items
    |> Enum.group_by(& &1.name)
    |> sort_each_day()

    render(conn, :activity,
      activity_log: activity_log,
      grouped_by_date: sorted_by_insert,
      grouped_by_source: grouped_by_source,
      grouped_by_item: grouped_by_item
    )
  end

  def sort_each_day(grouped_by_date) do
    inner_lists = for y <- for(x <- grouped_by_date, do: Kernel.elem(x, 1)), do: y

    sorted_and_tupled_lists =
      Enum.map(inner_lists, fn inner_list ->
        sorted_inner_list = Enum.sort_by(inner_list, & &1.inserted, {:desc, DateTime})
        # if Kernel.elem(Enum.fetch!(grouped_by_date, 0), 0) == "disbursement" do
        #   {List.first(inner_list).source, sorted_inner_list}
        # else
        #   {List.first(inner_list).occured_at, sorted_inner_list}
        # end
        cond do
          Kernel.elem(Enum.fetch!(grouped_by_date, 0), 0) == "disbursement" -> {List.first(inner_list).source, sorted_inner_list}
          Kernel.elem(Enum.fetch!(grouped_by_date, 0), 0) == "intake" -> {List.first(inner_list).source, sorted_inner_list}
          Kernel.elem(Enum.fetch!(grouped_by_date, 0), 0) == "item_history" -> {List.first(inner_list).source, sorted_inner_list}
           is_struct(Kernel.elem(Enum.fetch!(grouped_by_date, 0), 0), Date) -> {List.first(inner_list).occured_at, sorted_inner_list}
           true -> if List.first(inner_list).source == "item_history" do
          {List.first(inner_list).item_name, sorted_inner_list}
           else
            {List.first(inner_list).name, sorted_inner_list}
           end
        end
      end)

    sorted_and_tupled_lists
  end

  def format_source_names(grouped_list) do
    Enum.map(grouped_list, fn {source, items}->
      new_source=
      case source do
        "disbursement" -> "Disbursement"
        "intake" -> "Intake"
        "item_history" -> "Item History"
        _ -> "No Category"
      end
      {new_source, items}
    end)
  end
end
