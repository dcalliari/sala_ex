defmodule SalaChatWeb.LessonController do
  use SalaChatWeb, :controller

  alias SalaChat.Lessons
  alias SalaChat.Lessons.Lesson

  action_fallback SalaChatWeb.FallbackController

  def index(conn, params) do
    case params do
      %{"class_id" => class_id} ->
        lessons = Lessons.list_lessons_by_class(class_id)
        render(conn, :index, lessons: lessons)

      _ ->
        lessons = Lessons.list_lessons()
        render(conn, :index, lessons: lessons)
    end
  end

  def create(conn, %{"lesson" => lesson_params}) do
    with {:ok, %Lesson{} = lesson} <- Lessons.create_lesson(lesson_params) do
      lesson = SalaChat.Repo.preload(lesson, :class)

      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/lessons/#{lesson.id}")
      |> render(:show, lesson: lesson)
    end
  end

  def show(conn, %{"id" => id}) do
    with {:ok, lesson} <- Lessons.get_lesson(id) do
      render(conn, :show, lesson: lesson)
    end
  end

  def update(conn, %{"id" => id, "lesson" => lesson_params}) do
    with {:ok, lesson} <- Lessons.get_lesson(id),
         {:ok, %Lesson{} = lesson} <- Lessons.update_lesson(lesson, lesson_params) do
      lesson = SalaChat.Repo.preload(lesson, :class)
      render(conn, :show, lesson: lesson)
    end
  end

  def delete(conn, %{"id" => id}) do
    with {:ok, lesson} <- Lessons.get_lesson(id),
         {:ok, %Lesson{}} <- Lessons.delete_lesson(lesson) do
      send_resp(conn, :no_content, "")
    end
  end

  def validate_access(conn, %{"access_code" => access_code}) do
    case Lessons.validate_lesson_access(access_code) do
      {:ok, lesson} ->
        render(conn, :show, lesson: lesson)

      {:error, :invalid_code} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Código de acesso inválido"})

      {:error, :lesson_not_active} ->
        conn
        |> put_status(:forbidden)
        |> json(%{error: "Aula não está ativa no momento"})
    end
  end

  def active_lessons(conn, _params) do
    lessons = Lessons.list_active_lessons()
    render(conn, :index, lessons: lessons)
  end

  def qr_code(conn, %{"id" => id}) do
    with {:ok, lesson} <- Lessons.get_lesson(id),
         {:ok, qr_code_png} <- Lessons.generate_qr_code_png(lesson) do
      conn
      |> put_resp_content_type("image/png")
      |> send_resp(200, qr_code_png)
    else
      {:error, :not_found} ->
        conn
        |> put_status(:not_found)
        |> json(%{error: "Aula não encontrada"})

      {:error, _reason} ->
        conn
        |> put_status(:internal_server_error)
        |> json(%{error: "Erro ao gerar QR Code"})
    end
  end
end
