defmodule HeadsUpWeb.AdminIncidentLive.Index do
  alias HeadsUp.Admin
  use HeadsUpWeb, :live_view

  # on_mount {HeadsUpWeb.UserAuth, :ensure_authenticated}

  def mount(_params, _session, socket) do
    socket =
      socket
      |> assign(:page_title, "List Incidents")
      |> stream(:incidents, Admin.list_incidents())

    {:ok, socket}
  end

  def render(assigns) do
    ~H"""
    <div class="admin-index">
      <.button phx-click={JS.toggle(to: "#joke", in: "fade-in", out: "fade-out")}>
        Toggle Joke
      </.button>

      <div id="joke" class="joke hidden" phx-click={JS.toggle_class("blur")}>
        Why shouldn't you trust trees?
      </div>
      <.header class="mt-6">
        {@page_title}
        <:actions>
          <.link navigate={~p"/admin/incidents/new"} class="button">
            New Incident
          </.link>
        </:actions>
      </.header>
      <.table
        id="incidents"
        rows={@streams.incidents}
        row_click={fn {_, incident} -> JS.navigate(~p"/incidents/#{incident}") end}
      >
        <:col :let={{_dom_id, incident}} label="Name">
          <.link navigate={~p"/incidents/#{incident}"}>
            {incident.name}
          </.link>
        </:col>
        <:col :let={{_dom_id, incident}} label="Status">
          <.badge status={incident.status} />
        </:col>
        <:col :let={{_dom_id, incident}} label="Priority">
          {incident.priority}
        </:col>
        <:col :let={{_dom_id, incident}} label="Heroic Response #">
          {incident.heroic_response_id}
        </:col>
        <:action :let={{_dom_id, incident}}>
          <.link navigate={~p"/admin/incidents/#{incident}/edit"}>
            Edit
          </.link>
        </:action>
        <:action :let={{dom_id, incident}}>
          <%!-- <.link phx-click="delete" phx-value-id={incident.id} data-confirm="Are you sure?">
            <.icon name="hero-trash" class="h-4 w-4" />
          </.link> --%>
          <.link
            phx-click={delete_and_hide(dom_id, incident)}
            phx-value-id={incident.id}
            data-confirm="Are you sure?"
          >
            <.icon name="hero-trash" class="h-4 w-4" />
          </.link>
        </:action>
        <:action :let={{_dom_id, incident}}>
          <.link phx-click="draw-response" phx-value-id={incident.id}>
            Draw Response
          </.link>
        </:action>
      </.table>
    </div>
    """
  end

  def handle_event("delete", %{"id" => id}, socket) do
    incident = Admin.get_incident!(id)
    Admin.delete_incident(incident)
    socket = socket |> stream_delete(:incidents, incident)
    {:noreply, socket}
  end

  def handle_event("draw-response", %{"id" => id}, socket) do
    incident = Admin.get_incident!(id)

    socket =
      case Admin.draw_heroic_response(incident) do
        {:ok, incident} ->
          socket
          |> put_flash(:info, "Heroic response drawn!")
          |> stream_insert(:incidents, incident)

        {:error, error} ->
          socket |> put_flash(:error, error)
      end

    {:noreply, socket}
  end

  defp delete_and_hide(dom_id, incident) do
    JS.push("delete", value: %{id: incident.id})
    |> JS.add_class("fade-out", to: "##{dom_id}")
  end
end
