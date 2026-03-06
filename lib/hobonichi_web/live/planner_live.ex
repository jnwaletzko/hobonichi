defmodule HobonichiWeb.PlannerLive do
  use HobonichiWeb, :live_view

  alias Hobonichi.Planner

  @hours 6..23

  @impl true
  def mount(_params, _session, socket) do
    {:ok, assign(socket, hours: Enum.to_list(@hours), editing: nil)}
  end

  @impl true
  def handle_params(params, _uri, socket) do
    date = parse_date(params)
    {:ok, entry} = Planner.get_or_create_entry(date)
    changeset = Planner.change_entry(entry)

    {:noreply,
     socket
     |> assign(
       date: date,
       entry: entry,
       form: to_form(changeset),
       page_title: format_date(date)
     )}
  end

  defp parse_date(%{"date" => date_str}) do
    case Date.from_iso8601(date_str) do
      {:ok, date} -> date
      _ -> Date.utc_today()
    end
  end

  defp parse_date(_), do: Date.utc_today()

  @impl true
  def handle_event("save_field", %{"field" => field, "value" => value}, socket) do
    attrs = %{field => value}

    case Planner.update_entry(socket.assigns.entry, attrs) do
      {:ok, entry} ->
        {:noreply,
         socket
         |> assign(entry: entry, editing: nil)
         |> put_flash(:info, "Saved")}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def handle_event("save_schedule", %{"hour" => hour, "value" => value}, socket) do
    schedule = Map.put(socket.assigns.entry.schedule || %{}, hour, value)

    case Planner.update_entry(socket.assigns.entry, %{schedule: schedule}) do
      {:ok, entry} ->
        {:noreply, assign(socket, entry: entry, editing: nil)}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def handle_event("set_mood", %{"mood" => mood}, socket) do
    case Planner.update_entry(socket.assigns.entry, %{mood: mood}) do
      {:ok, entry} ->
        {:noreply, assign(socket, entry: entry)}

      {:error, changeset} ->
        {:noreply, assign(socket, form: to_form(changeset))}
    end
  end

  def handle_event("edit", %{"field" => field}, socket) do
    {:noreply, assign(socket, editing: field)}
  end

  def handle_event("cancel_edit", _, socket) do
    {:noreply, assign(socket, editing: nil)}
  end

  defp format_date(date) do
    day_name = Calendar.strftime(date, "%A")
    month_name = Calendar.strftime(date, "%B")
    "#{day_name}, #{month_name} #{date.day}, #{date.year}"
  end

  defp format_day_of_week(date) do
    Calendar.strftime(date, "%A")
  end

  defp format_month_day(date) do
    Calendar.strftime(date, "%B %-d")
  end

  defp prev_date(date), do: Date.add(date, -1)
  defp next_date(date), do: Date.add(date, 1)

  defp today?(date), do: date == Date.utc_today()

  defp format_hour(hour) when hour < 12, do: "#{hour} AM"
  defp format_hour(12), do: "12 PM"
  defp format_hour(hour), do: "#{hour - 12} PM"

  defp schedule_value(entry, hour) do
    (entry.schedule || %{})[to_string(hour)] || ""
  end

  defp mood_selected?(entry, mood) do
    entry.mood == mood
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="planner-page max-w-3xl mx-auto">
      <%!-- Date Navigation --%>
      <nav class="flex items-center justify-between mb-8 pb-4 border-b border-stone-200">
        <.link
          patch={~p"/day/#{prev_date(@date)}"}
          class="text-stone-400 hover:text-stone-700 transition-colors p-2"
        >
          <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" viewBox="0 0 20 20" fill="currentColor">
            <path fill-rule="evenodd" d="M12.707 5.293a1 1 0 010 1.414L9.414 10l3.293 3.293a1 1 0 01-1.414 1.414l-4-4a1 1 0 010-1.414l4-4a1 1 0 011.414 0z" clip-rule="evenodd" />
          </svg>
        </.link>

        <div class="text-center">
          <p class="text-xs tracking-[0.3em] uppercase text-stone-400 mb-1">
            <%= format_day_of_week(@date) %>
          </p>
          <h1 class="text-2xl font-light text-stone-800 tracking-wide">
            <%= format_month_day(@date) %>
          </h1>
          <p class="text-xs text-stone-400 mt-1"><%= @date.year %></p>
        </div>

        <.link
          patch={~p"/day/#{next_date(@date)}"}
          class="text-stone-400 hover:text-stone-700 transition-colors p-2"
        >
          <svg xmlns="http://www.w3.org/2000/svg" class="h-5 w-5" viewBox="0 0 20 20" fill="currentColor">
            <path fill-rule="evenodd" d="M7.293 14.707a1 1 0 010-1.414L10.586 10 7.293 6.707a1 1 0 011.414-1.414l4 4a1 1 0 010 1.414l-4 4a1 1 0 01-1.414 0z" clip-rule="evenodd" />
          </svg>
        </.link>
      </nav>

      <.link
        :if={!today?(@date)}
        patch={~p"/"}
        class="block text-center text-xs text-stone-400 hover:text-stone-600 mb-6 transition-colors"
      >
        Return to today
      </.link>

      <%!-- Mood Selector --%>
      <div class="mb-8 text-center">
        <p class="text-xs tracking-[0.2em] uppercase text-stone-400 mb-3">How are you feeling?</p>
        <div class="flex justify-center gap-3">
          <button
            :for={mood <- ~w(great good okay low rough)}
            phx-click="set_mood"
            phx-value-mood={mood}
            class={[
              "px-3 py-1.5 rounded-full text-xs tracking-wide transition-all",
              if(mood_selected?(@entry, mood),
                do: "bg-stone-800 text-white",
                else: "bg-stone-100 text-stone-500 hover:bg-stone-200"
              )
            ]}
          >
            <%= mood %>
          </button>
        </div>
      </div>

      <%!-- Daily Motto / Intention --%>
      <section class="mb-8 p-6 bg-stone-50 rounded-lg border border-stone-100">
        <h2 class="text-xs tracking-[0.2em] uppercase text-stone-400 mb-3">
          Today's Intention
        </h2>
        <%= if @editing == "motto" do %>
          <form phx-submit="save_field" class="space-y-2">
            <input type="hidden" name="field" value="motto" />
            <textarea
              name="value"
              rows="2"
              class="w-full border-0 bg-white rounded-md text-stone-700 text-sm
                     focus:ring-1 focus:ring-stone-300 resize-none
                     placeholder:text-stone-300 italic"
              placeholder="What guides you today?"
              autofocus
            ><%= @entry.motto %></textarea>
            <div class="flex gap-2 justify-end">
              <button type="button" phx-click="cancel_edit"
                      class="text-xs text-stone-400 hover:text-stone-600 px-3 py-1">
                Cancel
              </button>
              <button type="submit"
                      class="text-xs bg-stone-800 text-white px-3 py-1 rounded hover:bg-stone-700">
                Save
              </button>
            </div>
          </form>
        <% else %>
          <p
            phx-click="edit"
            phx-value-field="motto"
            class="text-stone-600 italic cursor-pointer hover:text-stone-800 transition-colors text-sm min-h-[2rem]"
          >
            <%= @entry.motto || "Click to set your intention for today..." %>
          </p>
        <% end %>
      </section>

      <%!-- Daily Schedule --%>
      <section class="mb-8">
        <h2 class="text-xs tracking-[0.2em] uppercase text-stone-400 mb-4">Schedule</h2>
        <div class="space-y-0">
          <div
            :for={hour <- @hours}
            class="group flex items-start border-t border-stone-100 py-2 hover:bg-stone-50/50 transition-colors"
          >
            <span class="w-16 flex-shrink-0 text-xs text-stone-400 pt-1 font-mono">
              <%= format_hour(hour) %>
            </span>
            <%= if @editing == "schedule-#{hour}" do %>
              <form phx-submit="save_schedule" class="flex-1 flex gap-2">
                <input type="hidden" name="hour" value={hour} />
                <input
                  type="text"
                  name="value"
                  value={schedule_value(@entry, hour)}
                  class="flex-1 border-0 border-b border-stone-300 bg-transparent text-sm
                         text-stone-700 focus:ring-0 focus:border-stone-500 px-0 py-0"
                  autofocus
                  phx-keydown="cancel_edit"
                  phx-key="Escape"
                />
                <button type="submit" class="text-xs text-stone-400 hover:text-stone-600">
                  Save
                </button>
              </form>
            <% else %>
              <p
                phx-click="edit"
                phx-value-field={"schedule-#{hour}"}
                class="flex-1 text-sm text-stone-600 cursor-pointer min-h-[1.5rem] px-1"
              >
                <%= schedule_value(@entry, hour) %>
              </p>
            <% end %>
          </div>
        </div>
      </section>

      <%!-- Notes --%>
      <section class="mb-8">
        <h2 class="text-xs tracking-[0.2em] uppercase text-stone-400 mb-3">Notes</h2>
        <%= if @editing == "notes" do %>
          <form phx-submit="save_field" class="space-y-2">
            <input type="hidden" name="field" value="notes" />
            <textarea
              name="value"
              rows="6"
              class="w-full border border-stone-200 rounded-md text-stone-700 text-sm
                     focus:ring-1 focus:ring-stone-300 resize-y bg-white
                     placeholder:text-stone-300"
              placeholder="Jot down anything on your mind..."
              autofocus
            ><%= @entry.notes %></textarea>
            <div class="flex gap-2 justify-end">
              <button type="button" phx-click="cancel_edit"
                      class="text-xs text-stone-400 hover:text-stone-600 px-3 py-1">
                Cancel
              </button>
              <button type="submit"
                      class="text-xs bg-stone-800 text-white px-3 py-1 rounded hover:bg-stone-700">
                Save
              </button>
            </div>
          </form>
        <% else %>
          <div
            phx-click="edit"
            phx-value-field="notes"
            class="min-h-[6rem] p-4 border border-stone-100 rounded-md cursor-pointer
                   hover:border-stone-200 transition-colors"
          >
            <p class="text-sm text-stone-600 whitespace-pre-wrap">
              <%= @entry.notes || "Click to add notes..." %>
            </p>
          </div>
        <% end %>
      </section>

      <%!-- Daily Reflection --%>
      <section class="mb-12 p-6 bg-stone-50 rounded-lg border border-stone-100">
        <h2 class="text-xs tracking-[0.2em] uppercase text-stone-400 mb-3">
          Evening Reflection
        </h2>
        <%= if @editing == "reflection" do %>
          <form phx-submit="save_field" class="space-y-2">
            <input type="hidden" name="field" value="reflection" />
            <textarea
              name="value"
              rows="4"
              class="w-full border-0 bg-white rounded-md text-stone-700 text-sm
                     focus:ring-1 focus:ring-stone-300 resize-y
                     placeholder:text-stone-300"
              placeholder="What did you learn today? What are you grateful for?"
              autofocus
            ><%= @entry.reflection %></textarea>
            <div class="flex gap-2 justify-end">
              <button type="button" phx-click="cancel_edit"
                      class="text-xs text-stone-400 hover:text-stone-600 px-3 py-1">
                Cancel
              </button>
              <button type="submit"
                      class="text-xs bg-stone-800 text-white px-3 py-1 rounded hover:bg-stone-700">
                Save
              </button>
            </div>
          </form>
        <% else %>
          <p
            phx-click="edit"
            phx-value-field="reflection"
            class="text-stone-600 cursor-pointer hover:text-stone-800 transition-colors text-sm min-h-[3rem]"
          >
            <%= @entry.reflection || "Click to reflect on your day..." %>
          </p>
        <% end %>
      </section>

      <%!-- Footer --%>
      <footer class="text-center pb-8 border-t border-stone-100 pt-6">
        <p class="text-xs text-stone-300 tracking-[0.3em] uppercase">Hobonichi</p>
        <p class="text-xs text-stone-300 mt-1">One day, one page.</p>
      </footer>
    </div>
    """
  end
end
