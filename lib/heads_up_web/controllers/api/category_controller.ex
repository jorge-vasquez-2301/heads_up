defmodule HeadsUpWeb.Api.CategoryController do
  alias HeadsUp.Categories
  use HeadsUpWeb, :controller

  def show(conn, %{"id" => id}) do
    category = Categories.get_category_with_incidents!(id)

    render(conn, :show, category: category)
  end
end
