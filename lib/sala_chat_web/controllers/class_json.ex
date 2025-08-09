defmodule SalaChatWeb.ClassJSON do
  alias SalaChat.Classes.Class

  @doc """
  Renders a list of classes.
  """
  def index(%{classes: classes}) do
    %{data: for(class <- classes, do: data(class))}
  end

  @doc """
  Renders a single class.
  """
  def show(%{class: class}) do
    %{data: data(class)}
  end

  defp data(%Class{} = class) do
    %{
      id: class.id,
      name: class.name,
      description: class.description,
      created_at: class.inserted_at,
      updated_at: class.updated_at
    }
  end
end
