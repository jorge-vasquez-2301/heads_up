defmodule HeadsUp.Tips do
  def list do
    [
      %{
        id: 1,
        text: "Slow is smooth, and smooth is fast! 🐢"
      },
      %{
        id: 2,
        text: "Working with a buddy is always a smart move. 👯‍♂️"
      },
      %{
        id: 3,
        text: "Take it easy and enjoy! 😊"
      }
    ]
  end

  def get(id) when is_integer(id) do
    Enum.find(list(), &(&1.id == id))
  end

  def get(id) when is_binary(id) do
    String.to_integer(id) |> get()
  end
end
