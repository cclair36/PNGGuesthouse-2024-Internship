defmodule InventoryManagement.Repo.Migrations.AddConstraintsItem do
  use Ecto.Migration

  def change do
    create constraint("item", :quantity_must_not_be_negative, check: "quantity >= 0")

    # The same Item may not be added to a Disbursement more than once
    # (but the Item's quantity value can be more than 1)
    create unique_index("disbursed_item", [:disbursement_id, :item_id])
  end
end
