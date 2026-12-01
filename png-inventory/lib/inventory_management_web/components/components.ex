defmodule InventoryManagementWeb.Components do
  use Phoenix.Component

  import InventoryManagementWeb.CoreComponents

  attr :placeholder, :string
  attr :changeset, :any
  attr :id, :string
  attr :name, :string

  attr :field, Phoenix.HTML.FormField,
    doc: "a form field struct retrieved from the form, for example: @form[:email]"

  attr :errors, :list, default: []
  attr :rest, :global, include: ~w(disabled form name value)

  def s_dropdown(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns =
      assigns
      |> assign(:type, "text")
      |> assign(:errors, Enum.map(field.errors, &translate_error(&1)))
      |> assign_new(:name, fn -> field.name end)
      |> assign_new(:value, fn -> field.value end)

    ~H"""
    <div phx-feedback-for={@field.name}>
      <label for={@id} class="block text-sm gap: 10px font-semibold leading-6 text-zinc-800 mb-2">
        Submitter
      </label>

      <input
        type={@type}
        autocomplete="off"
        list={@id}
        placeholder={@placeholder}
        name={@name}
        value={Phoenix.HTML.Form.normalize_value(@type, @value)}
        maxlength="250"
        class={[
          "mt-2 placeholder-zinc-400 text-zinc-900 block w-full rounded-lg",
          "text-zinc-900",
          "focus:ring-0 sm:text-sm sm:leading-6",
          "phx-no-feedback:border-zinc-100 phx-no-feedback:focus:border-zinc-100",
          @errors == [] && "border-zinc-300 focus:border-zinc-400",
          @errors != [] && "border-rose-400 focus:border-rose-400"
        ]}
        placeholder={@placeholder}
      />
      <.error :for={msg <- @errors}><%= msg %></.error>
      <datalist id={@id}>
        <% sorted_list = Enum.sort_by(InventoryManagementWeb.IntakeHTML.submitter_dropdown(@changeset), &Keyword.get(&1, :key), :asc) %>
        <%= for option <- sorted_list do %>
          <option class="text-black" value={Keyword.fetch!(option, :key)}></option>
        <% end %>
      </datalist>
    </div>
    """
  end

  attr :placeholder, :string, default: "Filter..."
  attr :id, :string
  attr :name, :string, doc: "HTML input name"

  attr :field, Phoenix.HTML.FormField,
    doc: "a form field struct retrieved from the form, for example: @form[:email]"

  attr :changeset, :any
  attr :errors, :list, default: []
  attr :rest, :global, include: ~w(disabled form name value)
  attr :list_id, :string
  attr :include_deleted, :boolean, default: false

  def i_dropdown(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns =
      assigns
      |> assign(:errors, Enum.map(field.errors, &translate_error(&1)))
      |> assign_new(:name, fn -> field.name end)
      |> assign_new(:value, fn -> field.value end)

    ~H"""
    <%!-- <div>
    <label for = {@id} class = "block text-sm font-semibold leading-6 text-zinc-800"> Item Intaking </label>
    <%!-- <input autocomplete = "false" list= {@id} placeholder={@placeholder} name = {@name} class={[
          "placeholder-zinc-900 mt-3 block w-full h-full rounded-lg text-zinc-900 border border-gray-300 focus:ring-0 sm:text-sm sm:leading-3",
          "min-h-[3rem] phx-no-feedback:border-zinc-100 phx-no-feedback:focus:border-zinc-100" ]} placeholder= {@placeholder} name= {@name}/> --%>

    <style>
      .dropdown{
        max-height: 500px;
        width: 600px;
        margin: 0;
      }
    </style>
    <div phx-feedback-for={@name} f>
      <label for="textbox" class="block text-sm font-semibold leading-6 text-zinc-800 mb-2">
        Item Intaking
      </label>
      <input
        type="text"
        autocomplete="off"
        id="textbox"
        class="mb-2 rounded-md"
        placeholder={@placeholder}
      />
      <ul id = {@list_id} class={[
        "dropdown flex flex-col border-gray-500 border-2 rounded-lg overflow-auto p-2 max-w-full",
        @errors == [] && "border-zinc-300 focus:border-zinc-400",
        @errors != [] && "border-rose-400 focus:border-rose-400"
      ]}>
        <%= for option <- InventoryManagementWeb.IntakeHTML.item_dropdown(@changeset, include_deleted: @include_deleted) do %>
          <li>
          <hr style="height:5px">
              <label class="label-trick block w-full rounded-lg p-3 border-orange-500 rounded-lg h-auto">
                <input type="radio" name={@name} value={Keyword.fetch!(option, :key)} />
                <span class="break-words"><%= Keyword.fetch!(option, :value) %></span>
              </label>
          </li>
        <% end %>
      </ul>
      <.error :for={msg <- @errors}>
        <%= msg %>
      </.error>
    </div>

    <script>
      // Type-ahead Search
      const input = document.getElementById("textbox")
      input.addEventListener("input", () =>{

        const inputValue = input.value.toLowerCase();

       document.querySelectorAll("ul > li").forEach((item) => {
          const textItem = item.textContent.toLowerCase();
          // All inputs of type radio: this variable is only being used to check
          // if it is checked and doesn't hide it, and therefore is applicable
          // to all instances of the radio button
          const items = item.querySelector('input[type="radio"]')
          if(!textItem.includes(inputValue) && items.checked != true){
            item.hidden=true;
          }
          else{
            item.hidden=false;
          }
        });
      });

      // Preselects Item if the radio's value is the @value
      const listElement = document.querySelector(`ul[id = "<%= @list_id %>"]`)

      document.addEventListener("DOMContentLoaded", () => {
        // make this more specific - will this access other objects in the future?
        const radioButtons = listElement.querySelectorAll(`input[type=radio]`);
        radioButtons.forEach(radio => {
          if(radio.value === "<%= @value %>"){
              radio.checked = true;
          }
        });
      });
    </script>
    """
  end

  attr :topic, :string, doc: "Name of item updated"

  def edit_note(assigns) do
    ~H"""
    <div class="mt-4 bg-gray-100 p-4 rounded-lg">
      <h4>
        Please note that editing this <%= @topic %> will not edit the quantity or price - these must be manually updated!
      </h4>
    </div>
    """
  end

  @doc """
  Provides a checkbox input accepting multiple selections for a single form field.

  Adapted from example written by Chris McCord.
  Source: https://github.com/phoenixframework/phoenix/pull/5506#issuecomment-1930701064

  ## Examples

      <.checkbox_group field={@form[:tip]}>
        <:checkbox value="0">No Tip</:checkbox>
        <:checkbox value="10">10%</:checkbox>
        <:checkbox value="20">20%</:checkbox>
      </.checkbox_group>
  """
  attr :id, :any, default: nil
  attr :label, :string, default: nil

  attr :field, Phoenix.HTML.FormField,
    doc: "a form field struct retrieved from the form, for example: @form[:email]"

  attr :errors, :list, default: []
  attr :help, :string, default: nil
  attr :rest, :global, doc: "the arbitrary HTML attributes to add to the element"

  attr :options, :list, default: []

  slot :checkbox, required: true do
    attr :value, :string, required: true
    attr :checked, :boolean
  end

  slot :inner_block

  def checkbox_group(%{field: %Phoenix.HTML.FormField{} = field} = assigns) do
    assigns =
      assigns
      |> assign(id: assigns.id || field.id)
      |> assign(:errors, Enum.map(field.errors, &translate_error(&1)))

    ~H"""
    <fieldset phx-feedback-for={@field.name} id={@id} {@rest}>
      <legend class="mb-2 text-sm font-semibold text-zinc-800"><%= @label %></legend>
      <%= render_slot(@inner_block) %>
      <div
        :for={{%{value: value, checked: checked} = checkbox, idx} <- Enum.with_index(@checkbox)}
        class="flex items-center gap-3"
      >
        <input
          type="checkbox"
          name={@field.name <> "[]"}
          id={"#{@field.id}-#{idx}"}
          value={value}
          checked={checked || false}
          class={[
            "rounded text-zinc-900 focus:ring-0 disabled:bg-zinc-50 disabled:text-zinc-500 disabled:border-zinc-200",
            @errors == [] && "border-zinc-300 focus:border-zinc-400",
            @errors != [] && "border-rose-400 focus:border-rose-400"
          ]}
        />
        <label for={"#{@field.id}-#{idx}"} class="text-sm leading-6 text-zinc-600">
          <%= render_slot(checkbox) %>
        </label>
      </div>
      <span :if={@help} class="text-xs text-zinc-600"><%= @help %></span>
      <.error :for={msg <- @errors}><%= msg %></.error>
    </fieldset>
    """
  end

  @doc """
  Hide inputs in the DOM according to search input and their label.

  Adds a headless <form> to the document's body to manage the search input
  separately from the component's HTML context.
  """
  attr :label, :string, required: true
  attr :inputs, :string, required: true, doc: "A CSS selector matching inputs to filter"
  attr :class, :string, default: ""
  attr :rest, :global, doc: "the arbitrary HTML attributes to add to the element"

  def filter_inputs(assigns) do
    assigns =
      assigns
      |> assign(:headless_form_html_id, "filter_inputs_form_#{:rand.uniform(100)}")
      |> assign(:search_input_id, "filter_inputs_search_input_#{:rand.uniform(100)}")

    ~H"""
    <div class={"js-only #{@class}"} {@rest}>
      <label>
        <span class="text-xs leading-6 text-zinc-700"><%= @label %></span>
      </label>
      <div>
        <input
          type="search"
          name="search"
          autocomplete="off"
          id={@search_input_id}
          form={@headless_form_html_id}
          class="rounded-lg text-zinc-900 focus:ring-0 sm:text-sm sm:leading-6 disabled:bg-zinc-50 disabled:text-zinc-500 disabled:border-zinc-200 phx-no-feedback:border-zinc-300 phx-no-feedback:focus:border-zinc-400 border-zinc-300 focus:border-zinc-400"
        />
        <button
          type="submit"
          form={@headless_form_html_id}
          class="rounded-lg bg-zinc-900 hover:bg-zinc-700 active:text-white/80 py-2 px-3 text-sm font-semibold leading-6 text-white "
        >
          <.icon name="hero-magnifying-glass" /> Filter
        </button>
      </div>
    </div>

    <script type="module">
      // Variables from Elixir
      const formId = "<%= @headless_form_html_id %>";
      const searchInputId = "<%= @search_input_id %>";
      const inputsToFilterSelector = "<%= @inputs %>";

      // Side-Effect
      injectHeadlessForm(formId)

      // Main
      document.addEventListener("DOMContentLoaded", () => {
        // Select DOM Elements
        const form = document.getElementById(formId);
        const inputs = document.querySelectorAll(inputsToFilterSelector);

        // Auto-Submit Filter Form on Input
        document.getElementById(searchInputId).addEventListener('input', (event) => {
          event.currentTarget.form.requestSubmit();
        })

        // Filter inputs in DOM on Form Submit
        form.addEventListener('submit', (event) => {
          event.preventDefault();

          // Match the search input text (case-insensitive)
          const searchRegex = new RegExp(new FormData(form).get("search"), "i");

          // Hide/Show DOM Elements
          filterInputs(inputs, searchRegex)
        })
      })

      // Helper Functions

      function filterInputs(inputs, searchRegex) {
        for (const input of inputs) {
          // Filter unchecked inputs by search text. (Always show the checked inputs, even if they don't match)
          if (inputIsActive(input) || inputMatchesSearch(input, searchRegex)) {
            showInputAndLabels(input);
          } else {
            hideInputAndLabels(input);
          }
        }
      }

      /**
      * Insert Headless Search Form. Allows search inputs to be inside another
      * form without affecting the other form.
      */
      function injectHeadlessForm(formId) {
        const formElement = document.createElement("form");
        formElement.id = formId;
        document.body.appendChild(formElement);
      }

      function inputMatchesSearch(element, searchRegex) {
        let input = element instanceof HTMLInputElement
          ? element
          : element.querySelector('input');
        const allLabelsText = concatLabelText(input);
        return searchRegex.test(allLabelsText);
      }

      function inputIsActive(element) {
        let input = element instanceof HTMLInputElement
          ? element
          : element.querySelector('input');
        return input.checked === true || input.value !== "";
      }

      function concatLabelText(node) {
        const allLabels = [...node.labels.values()];
        return allLabels.map((label) => label.textContent.trim()).join(" ");
      }

      function showInputAndLabels(input) {
        hideInputAndLabels(input, false);
      }

      function hideInputAndLabels(input, hidden = true) {
        // Hide/Show the input
        input.hidden = hidden;
        // Hide/Show all labels attached to the input
        for (const label of input?.labels ?? []) {
          label.hidden = hidden;
        }
      }
    </script>

    <%!-- Disable with message if Javascript is not enabled --%>
    <noscript>
      <style>
        .js-only {
          display: none !important;
        }
      </style>
      <p class="my-2 text-xs text-zinc-600">
        <.icon name="hero-exclamation-circle" /> Enable JavaScript to allow filtering inputs.
      </p>
    </noscript>
    """
  end

  @doc """
  Section Header with theme styles
  """
  attr :class, :string, default: ""
  slot :inner_block

  def section(assigns) do
    ~H"""
    <section class={"mt-10 #{@class}"}>
      <%= render_slot(@inner_block) %>
    </section>
    """
  end

  @doc """
  Section Header with theme styles
  """
  attr :class, :string, default: ""
  slot :inner_block

  def section_header(assigns) do
    ~H"""
    <h2 class={"text-md font-semibold leading-8 text-zinc-800 #{@class}"}>
      <%= render_slot(@inner_block) %>
    </h2>
    """
  end
end
