alias HeadsUp.Incidents.Incident
alias HeadsUp.Repo
import Ecto.Query

defmodule HeadsUp.Incidents do
  def subscribe(incident_id) do
    Phoenix.PubSub.subscribe(HeadsUp.PubSub, "incident:#{incident_id}")
  end

  def broadcast(incident_id, message) do
    Phoenix.PubSub.broadcast(HeadsUp.PubSub, "incident:#{incident_id}", message)
  end

  def list do
    Repo.all(Incident)
  end

  def get!(id) do
    Repo.get!(Incident, id) |> Repo.preload([:category, heroic_response: :user])
  end

  def list_responses(incident) do
    incident
    |> Ecto.assoc(:responses)
    |> preload(:user)
    |> order_by(desc: :inserted_at)
    |> Repo.all()
  end

  def urgent(incident) do
    Process.sleep(2000)

    Incident
    |> where([i], i.id != ^incident.id)
    |> order_by(:priority)
    |> limit(3)
    |> Repo.all()
  end

  def filter(filter) do
    Incident
    |> with_status(filter["status"])
    |> search_by(filter["q"])
    |> with_category(filter["category"])
    |> sort(filter["sort_by"])
    |> preload(:category)
    |> Repo.all()
  end

  defp with_status(query, status) when status in ~w(pending resolved cancelled) do
    query |> where(status: ^status)
  end

  defp with_status(query, _), do: query

  defp with_category(query, slug) when slug in ["", nil], do: query

  defp with_category(query, slug) do
    from i in query,
      join: c in assoc(i, :category),
      where: c.slug == ^slug
  end

  defp search_by(query, q) when q in ["", nil], do: query

  defp search_by(query, q) do
    query |> where([i], ilike(i.name, ^"%#{q}%"))
  end

  defp sort(query, "name") do
    query |> order_by(:name)
  end

  defp sort(query, "priority_desc") do
    query |> order_by(desc: :priority)
  end

  defp sort(query, "priority_asc") do
    query |> order_by(:priority)
  end

  defp sort(query, "category") do
    from i in query,
      join: c in assoc(i, :category),
      order_by: c.name
  end

  defp sort(query, _) do
    query |> order_by(:id)
  end
end
