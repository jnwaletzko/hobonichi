defmodule Hobonichi.Repo.Migrations.CreateDailyEntries do
  use Ecto.Migration

  def change do
    create table(:daily_entries) do
      add :date, :date, null: false
      add :motto, :text
      add :schedule, :map, default: %{}
      add :notes, :text
      add :reflection, :text
      add :mood, :string

      timestamps(type: :utc_datetime)
    end

    create unique_index(:daily_entries, [:date])
  end
end
