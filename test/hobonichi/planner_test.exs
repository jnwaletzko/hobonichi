defmodule Hobonichi.PlannerTest do
  use Hobonichi.DataCase

  alias Hobonichi.Planner

  describe "get_or_create_entry/1" do
    test "creates a new entry for a date" do
      date = ~D[2026-03-06]
      {:ok, entry} = Planner.get_or_create_entry(date)

      assert entry.date == date
      assert entry.id
    end

    test "returns existing entry for a date" do
      date = ~D[2026-03-06]
      {:ok, first} = Planner.get_or_create_entry(date)
      {:ok, second} = Planner.get_or_create_entry(date)

      assert first.id == second.id
    end
  end

  describe "update_entry/2" do
    test "updates entry fields" do
      date = ~D[2026-03-06]
      {:ok, entry} = Planner.get_or_create_entry(date)

      {:ok, updated} = Planner.update_entry(entry, %{motto: "Be present"})

      assert updated.motto == "Be present"
    end
  end
end
