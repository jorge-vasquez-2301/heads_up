defmodule HeadsUpWeb.Api.CategoryJSON do
  def show(%{category: category}) do
    %{category: category_data(category)}
  end

  defp category_data(category) do
    %{
      id: category.id,
      name: category.name,
      slug: category.slug,
      incidents: for(incident <- category.incidents, do: incident_data(incident))
    }
  end

  defp incident_data(incident) do
    %{
      id: incident.id,
      name: incident.name,
      priority: incident.priority,
      status: incident.status,
      description: incident.description,
      category_id: incident.category_id
    }
  end
end
