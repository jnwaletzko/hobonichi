defmodule Hobonichi.Planner do
  @moduledoc """
  The Planner context manages daily entries.
  """

  import Ecto.Query
  alias Hobonichi.Repo
  alias Hobonichi.Planner.DailyEntry

  def get_entry_for_date(%Date{} = date) do
    Repo.get_by(DailyEntry, date: date)
  end

  def get_or_create_entry(%Date{} = date) do
    case get_entry_for_date(date) do
      nil ->
        %DailyEntry{}
        |> DailyEntry.changeset(%{date: date})
        |> Repo.insert()

      entry ->
        {:ok, entry}
    end
  end

  def update_entry(%DailyEntry{} = entry, attrs) do
    entry
    |> DailyEntry.changeset(attrs)
    |> Repo.update()
  end

  def change_entry(%DailyEntry{} = entry, attrs \\ %{}) do
    DailyEntry.changeset(entry, attrs)
  end

  def list_entries_for_month(year, month) do
    start_date = Date.new!(year, month, 1)
    end_date = Date.end_of_month(start_date)

    DailyEntry
    |> where([e], e.date >= ^start_date and e.date <= ^end_date)
    |> order_by([e], e.date)
    |> Repo.all()
  end
end
