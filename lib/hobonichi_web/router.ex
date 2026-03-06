defmodule HobonichiWeb.Router do
  use HobonichiWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {HobonichiWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  scope "/", HobonichiWeb do
    pipe_through :browser

    live "/", PlannerLive, :today
    live "/day/:date", PlannerLive, :day
  end

  if Application.compile_env(:hobonichi, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: HobonichiWeb.Telemetry
    end
  end
end
