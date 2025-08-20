defmodule HeadsUpWeb.TipController do
  alias HeadsUp.Tips
  use HeadsUpWeb, :controller

  def index(conn, _params) do
    emojis = ~w(💚 💜 💙) |> Enum.random() |> String.duplicate(5)
    render(conn, :index, tips: Tips.list(), emojis: emojis)
  end

  def show(conn, %{"id" => id}) do
    tip = Tips.get(id)
    render(conn, :show, tip: tip)
  end
end
