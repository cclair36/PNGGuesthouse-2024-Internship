# PNG Guesthouse Inventory Management System

Track stock and sales of items in the Papua New Guinea (PNG) Guesthouse Inventory.

Be sure to note the [Definitions](#definitions) Section.

## Document Status

- [x] ERD
- [x] Site Map / Routes
- [ ] List of Acceptance Criteria with Testable Attributes
- [ ] Repository with App Scaffold

## Business Domain

### Entity-Relationship Diagram

```mermaid
---
title: Inventory Management System
config: { er: { layoutDirection: TB } }
---
erDiagram

ITEM {
    name string UK "Essence of the item"
    price decimal "Papua New Guinean Kina ex. K25.00"
    price_updated datetime "When the price was last updated"
    quantity integer
    quantity_updated datetime "When the stock was last updated"
    deleted_at datetime "NULL. Use soft delete only"
}

INTAKE {
    occurred_at datetime "When the intake occurred"
    price_at_intake decimal "What was the price at time of intake"
    quantity integer "How many of the item was obtained?"
    submitter string "Name of the person who recorded the intake"
    notes text "NULL. Human-readable record for the intake"
}

DISBURSEMENT {
    occurred_at datetime "When the disbursement occurred"
    recipient string "Human-readable record of who received the disbursement"
    submitter string "Name of the person who recorded the disbursement"
}

DISBURSED_ITEM {
    quantity integer "How many of the item?"
    price_at_disbursement decimal "What was the price charged per item?"
}

QUICKBOOKS_PROJECT {
    project_id string "Project ID from QuickBooks"
    name string "Project Name from QuickBooks"
}

QUICKBOOKS_ACCOUNT {
    account_id string "Account ID from QuickBooks"
    name string "Account Name from QuickBooks"
}

SUBMITTER_AUTOCOMPLETE {
    name string UK "Name which has been submitted in the past, for autocomplete"
}

ITEM_HISTORY {
    action string "update/delete/create"
    field_name string "NULL. Name of field from ITEM table"
    value_before string "NULL. Value before update"
    value_after string "NULL. Value after update"
    inserted_at datetime "Time of the change"
    submitter string "Who made the change?"
}

ITEM ||--o{ INTAKE : "has many"
DISBURSEMENT }|--|| QUICKBOOKS_PROJECT : "has many"
DISBURSEMENT }|--|| QUICKBOOKS_ACCOUNT : "has many"
DISBURSEMENT ||--|{ DISBURSED_ITEM : "has many"
DISBURSED_ITEM }o--|| ITEM : "has many"

ITEM ||--o{ ITEM_HISTORY : "has many"
```

## Routes

### Pages

| HTTP Method | Path        | Notes                                                                                  |
| ----------- | ----------- | -------------------------------------------------------------------------------------- |
| GET         | `/`         | Home Page                                                                              |
| GET         | `/activity` | List of Manual Changes, Disbursements, & Intakes. Gold-Plating 🟨                      |
| GET         | `/reports`  | Finance Reports: Month x Project x Disbursement Totals. HTML & CSV format (format TBD) |

#### Home Page

- Big Buttons: <button>Intake</button> & <button>Disburse</button>
- 🟨 Recent Activity: last 10 items from Activity log with link to `/activity`
- 🟨 Alerts: List of Items with <10 (?) Inventory.

#### Activity Page 🟨

The activity page will synthesize activity from three sources. Each entry will be listed in chronological order.

- Intakes
- Disbursements
- Manual Updates to an Item

### CRUD Routes

The following entities each need [CRUD routes](#crud). (See [Definitions](#definitions) section.)

1. QuickBooks Account
1. QuickBooks Project
1. Disbursement
1. Item
1. Intake

### Other Requirements

- The following actions must cause additional side effects:
  - Altering a Disbursement adds the text of submitter to the Submitter Autocomplete table
  - Altering a Intake adds the text of submitter to the Submitter Autocomplete table
  - Manually changing an Item generates item history (POST/PUT/DELETE).
- Submitter field must allow any string input, not just autocompleted options from the database.
- Autocomplete table entries must be normalized before INSERT
  - First letter of each word capitalized
  - Trim whitespace from front and end
  - Retain spaces between words
- Disbursements List view should provide filtering (& CSV export ?)
  - Project
  - Date
- Intake page should allow inputting items via two methods (exclusive):
  - By Case: Has automatic calculator for total quantity and unit price
    - 2 cases. 20 in case. K100.00 => 40 items @ K2.50
  - Individually
    - Directly input 40 items @ K2.50
  - Normalize data into individual items on the backend
- There will be no Front-End representation or interaction for the following entities:
  - Disbursed Item
  - Submitter Autocomplete

## Reports

### Finance Monthly Totals

Provide Report as HTML table and CSV export.

> 💡 [HTTP content negotiation](https://developer.mozilla.org/en-US/docs/Web/HTTP/Content_negotiation) may be helpful:
>
> - Serve HTML if `Accept: text/html` HTTP header
> - Serve CSV if `Accept: text/csv` HTTP header

#### Fields

| Class     | Account | Recipients   | Total |
| --------- | ------- | ------------ | ----- |
| Project 1 | alpha   | name1, name2 | K1.00 |
| Project 1 | beta    | name1, name2 | K2.00 |
| Project 2 | alpha   | name3        | K5.00 |
| Project 2 | beta    | name3        | K8.00 |

#### Sample Query

> ❗️This query is untested and not guaranteed to be accurate!

```sql
-- PostgreSQL Dialect
SELECT
    project,
    account,
    CONCAT(recipient, ", ") AS recipients,
    SUM(disbursed_item.price * disbursed_item.quantity) AS total
FROM disbursements
    INNER JOIN disbursed_items ON disbursed_items.disbursement_id = disbursements.id
WHERE disbursement.occurred_at >= date_trunc('month', CURRENT_DATE)
GROUP BY project, account
```

> 💡 Database itself may be able to export a CSV directly.

## Unknowns

1. Authentication

   Another PNG app uses a single pre-shared key (password) to authenticate the app for all people with physical access to the machine which has the app installed.

   - This app could use the same approach.
   - Machine authentication: Client certificates, yubikey, etc.
   - Email authentication, if the branch uses email addresses which would be accessible to each user of this app.

## Definitions

### Gold-Plating

Gold-plating refers to parts of the project which, although reasonable, are not required for project completion. Items in this document which are "gold-plating" are indicated with the 🟨 icon. Only attempt these items if no other item will be delayed by that effort.

### CRUD

CRUD is an acronym for "Create, Read, Update, Delete".

These routes and HTTP Methods (verbs) comprising "CRUD", where

- `{entity}` is the name of the entity which is being operated on, e.g. "books".
- `:id` is a unique identifier of a single item which is being operated on.

| HTTP Method | Path            | Notes           |
| ----------- | --------------- | --------------- |
| GET         | `/{entity}`     | List            |
| GET         | `/{entity}/:id` | View            |
| GET         | `/{entity}/new` | Form            |
| POST        | `/{entity}`     | Create New      |
| PUT         | `/{entity}/:id` | Update Existing |
| DELETE      | `/{entity}/:id` | Delete          |

### Icon Table

| Icon | Name                                   |
| ---- | -------------------------------------- |
| 🟨   | Gold-Plating (See [definition](#crud)) |
| 💡   | Idea, suggestion only.                 |
| ❗️  | Warning                                |
