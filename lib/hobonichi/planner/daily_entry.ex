defmodule Hobonichi.Planner.DailyEntry do
  use Ecto.Schema
  import Ecto.Changeset

  schema "daily_entries" do
    field :date, :date
    field :motto, :string
    field :schedule, :map, default: %{}
    field :notes, :string
    field :reflection, :string
    field :mood, :string

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(daily_entry, attrs) do
    daily_entry
    |> cast(attrs, [:date, :motto, :schedule, :notes, :reflection, :mood])
    |> validate_required([:date])
    |> unique_constraint(:date)
  end
end
