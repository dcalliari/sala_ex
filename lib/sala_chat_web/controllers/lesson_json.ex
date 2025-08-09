defmodule SalaChatWeb.LessonJSON do
  alias SalaChat.Lessons.Lesson

  @doc """
  Renders a list of lessons.
  """
  def index(%{lessons: lessons}) do
    %{data: for(lesson <- lessons, do: data(lesson))}
  end

  @doc """
  Renders a single lesson.
  """
  def show(%{lesson: lesson}) do
    %{data: data(lesson)}
  end

  defp data(%Lesson{} = lesson) do
    base_data = %{
      id: lesson.id,
      title: lesson.title,
      start_time: lesson.start_time,
      end_time: lesson.end_time,
      access_code: lesson.access_code,
      class_id: lesson.class_id,
      is_active: Lesson.active?(lesson),
      is_finished: Lesson.finished?(lesson),
      created_at: lesson.inserted_at,
      updated_at: lesson.updated_at
    }

    case lesson.class do
      %Ecto.Association.NotLoaded{} ->
        base_data

      class when not is_nil(class) ->
        Map.put(base_data, :class, %{
          id: class.id,
          name: class.name,
          description: class.description
        })

      _ ->
        base_data
    end
  end
end
