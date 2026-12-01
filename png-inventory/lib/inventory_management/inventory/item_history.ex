defmodule InventoryManagement.Inventory.ItemHistory do
  use Ecto.Schema
  import Ecto.Changeset

  schema "item_history" do
    field :action, :string
    field :field_name, :string
    field :value_before, :string
    field :value_after, :string
    field :submitter, :string
    field :occured_at, :utc_datetime
    belongs_to :item, InventoryManagement.Inventory.Item, foreign_key: :item_id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(item_history, attrs) do
    item_history
    |> cast(attrs, [:action, :field_name, :value_before, :value_after, :submitter, :occured_at, :item_id])
    |> validate_required([:action, :submitter, :occured_at])
    |> foreign_key_constraint(:item)
    |> validate_inclusion(:action, ["created", "updated", "deleted"])
    |> validate_inclusion(:field_name, ["name","price", "quantity"])
    |> validate_change(
      :field_name,
      fn
        :field_name, nil ->
          # if field_name != nil, do: true, else: false end
          if attrs[:value_before] != nil or attrs[:value_after] != nil do
            # if field_name != nil do
              [:field_name, "Must be provided when a value has been changed"]
            # end
          else
            []
          end
          :field_name, _field_name -> []
      end)
      # case {attrs[:value_before], attrs[:value_after]} do
      #   {bf, af} when bf != nil and af != nil -> field_name != nil
      #   _ -> true
end
end


# def test(:field_name, field_name) do

# #   case {field_name, !(is_nil(attrs[:value_before])),  !(is_nil(attrs[:value_after]))} do
# # # A value for field_name is required if either value_before or value_after has a value
# #     # Otherwise, changeset passes
# #     {_, true, true} -> field_name != nil
# #     _ -> true
# #   end
#   case {field_name, attrs[:value_before],  attrs[:value_after]} do
# # A value for field_name is required if either value_before or value_after has a value
#     # Otherwise, changeset passes
#     {_, nil, nil} -> true
#     _ -> field_name != nil
#   end
# end
