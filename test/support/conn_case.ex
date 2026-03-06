defmodule HobonichiWeb.ConnCase do
  use ExUnit.CaseTemplate

  using do
    quote do
      @endpoint HobonichiWeb.Endpoint

      use HobonichiWeb, :verified_routes

      import Plug.Conn
      import Phoenix.ConnTest
      import HobonichiWeb.ConnCase
    end
  end

  setup tags do
    Hobonichi.DataCase.setup_sandbox(tags)
    {:ok, conn: Phoenix.ConnTest.build_conn()}
  end
end
