defmodule HobonichiWeb.PlannerLiveTest do
  use HobonichiWeb.ConnCase

  import Phoenix.LiveViewTest

  describe "PlannerLive" do
    test "renders today's planner page", %{conn: conn} do
      {:ok, view, html} = live(conn, ~p"/")

      assert html =~ "Today&#39;s Intention"
      assert html =~ "Schedule"
      assert html =~ "Notes"
      assert html =~ "Evening Reflection"
    end

    test "navigates to a specific date", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/day/2026-03-06")

      assert render(view) =~ "March 6"
    end

    test "can set mood", %{conn: conn} do
      {:ok, view, _html} = live(conn, ~p"/")

      view |> element("button", "great") |> render_click()

      assert render(view) =~ "bg-stone-800 text-white"
    end
  end
end
