defmodule HeadsUpWeb.EffortLive do
  use HeadsUpWeb, :live_view

  def mount(_params, _session, socket) do
    IO.inspect(self(), label: "MOUNT")

    if connected?(socket) do
      Process.send_after(self(), :tick, 2000)
    end

    {:ok, socket |> assign(responders: 0, minutes_per_responder: 10, page_title: "Effort")}
  end

  def render(assigns) do
    IO.inspect(self(), label: "RENDER")

    ~H"""
    <div class="effort">
      <h1>Community Love</h1>
      <section>
        <button phx-click="add" phx-value-quantity="3">
          + 3
        </button>
        <div>
          {@responders}
        </div>
        &times;
        <div>
          {@minutes_per_responder}
        </div>
        =
        <div>
          {@responders * @minutes_per_responder}
        </div>
      </section>

      <form phx-submit="recalculate">
        <label>Minutes Per Responder:</label>
        <input type="number" name="minutes" value={@minutes_per_responder} />
      </form>
    </div>
    """
  end

  def handle_event("add", %{"quantity" => quantity}, socket) do
    IO.inspect(self(), label: "ADD")
    {:noreply, socket |> update(:responders, &(&1 + String.to_integer(quantity)))}
  end

  def handle_event("recalculate", %{"minutes" => minutes}, socket) do
    {:noreply, socket |> assign(minutes_per_responder: String.to_integer(minutes))}
  end

  def handle_info(:tick, socket) do
    Process.send_after(self(), :tick, 2000)
    {:noreply, socket |> update(:responders, &(&1 + 3))}
  end
end
