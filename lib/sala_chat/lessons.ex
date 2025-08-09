defmodule SalaChat.Lessons do
  @moduledoc """
  Contexto para gerenciamento de aulas.
  """

  import Ecto.Query, warn: false
  alias SalaChat.Repo
  alias SalaChat.Lessons.Lesson
  alias SalaChat.Classes.Class

  @doc """
  Retorna a lista de aulas.

  ## Examples

      iex> list_lessons()
      [%Lesson{}, ...]

  """
  def list_lessons do
    Lesson
    |> preload(:class)
    |> Repo.all()
  end

  @doc """
  Retorna a lista de aulas de uma turma específica.

  ## Examples

      iex> list_lessons_by_class(class_id)
      [%Lesson{}, ...]

  """
  def list_lessons_by_class(class_id) do
    Lesson
    |> where([l], l.class_id == ^class_id)
    |> preload(:class)
    |> order_by([l], desc: l.start_time)
    |> Repo.all()
  end

  @doc """
  Retorna a lista de aulas ativas no momento.

  ## Examples

      iex> list_active_lessons()
      [%Lesson{}, ...]

  """
  def list_active_lessons do
    now = DateTime.utc_now()

    Lesson
    |> where([l], l.start_time <= ^now and l.end_time >= ^now)
    |> preload(:class)
    |> Repo.all()
  end

  @doc """
  Busca uma aula pelo ID.

  Raises `Ecto.NoResultsError` if the Lesson does not exist.

  ## Examples

      iex> get_lesson!(123)
      %Lesson{}

      iex> get_lesson!(456)
      ** (Ecto.NoResultsError)

  """
  def get_lesson!(id) do
    Lesson
    |> preload(:class)
    |> Repo.get!(id)
  end

  @doc """
  Busca uma aula pelo ID.

  ## Examples

      iex> get_lesson("123")
      {:ok, %Lesson{}}

      iex> get_lesson("456")
      {:error, :not_found}

  """
  def get_lesson(id) do
    case Lesson |> preload(:class) |> Repo.get(id) do
      nil -> {:error, :not_found}
      lesson -> {:ok, lesson}
    end
  end

  @doc """
  Busca uma aula pelo código de acesso.

  ## Examples

      iex> get_lesson_by_access_code("ABC123")
      {:ok, %Lesson{}}

      iex> get_lesson_by_access_code("INVALID")
      {:error, :not_found}

  """
  def get_lesson_by_access_code(access_code) do
    case Lesson |> preload(:class) |> Repo.get_by(access_code: access_code) do
      nil -> {:error, :not_found}
      lesson -> {:ok, lesson}
    end
  end

  @doc """
  Valida se uma aula pode ser acessada com o código fornecido.
  Verifica se a aula existe e se está no horário correto.

  ## Examples

      iex> validate_lesson_access("ABC123")
      {:ok, %Lesson{}}

      iex> validate_lesson_access("INVALID")
      {:error, :invalid_code}

      iex> validate_lesson_access("ABC123") # aula fora do horário
      {:error, :lesson_not_active}

  """
  def validate_lesson_access(access_code) do
    case get_lesson_by_access_code(access_code) do
      {:ok, lesson} ->
        if Lesson.active?(lesson) do
          {:ok, lesson}
        else
          {:error, :lesson_not_active}
        end

      {:error, :not_found} ->
        {:error, :invalid_code}
    end
  end

  @doc """
  Cria uma aula.

  ## Examples

      iex> create_lesson(%{field: value})
      {:ok, %Lesson{}}

      iex> create_lesson(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_lesson(attrs \\ %{}) do
    %Lesson{}
    |> Lesson.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Atualiza uma aula.

  ## Examples

      iex> update_lesson(lesson, %{field: new_value})
      {:ok, %Lesson{}}

      iex> update_lesson(lesson, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_lesson(%Lesson{} = lesson, attrs) do
    lesson
    |> Lesson.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deleta uma aula.

  ## Examples

      iex> delete_lesson(lesson)
      {:ok, %Lesson{}}

      iex> delete_lesson(lesson)
      {:error, %Ecto.Changeset{}}

  """
  def delete_lesson(%Lesson{} = lesson) do
    Repo.delete(lesson)
  end

  @doc """
  Retorna um %Ecto.Changeset{} para rastrear mudanças de aula.

  ## Examples

      iex> change_lesson(lesson)
      %Ecto.Changeset{data: %Lesson{}}

  """
  def change_lesson(%Lesson{} = lesson, attrs \\ %{}) do
    Lesson.changeset(lesson, attrs)
  end

  @doc """
  Gera um QR Code para o código de acesso da aula.

  ## Examples

      iex> generate_qr_code(lesson)
      {:ok, qr_code_data}

      iex> generate_qr_code(lesson)
      {:error, reason}

  """
  def generate_qr_code(%Lesson{} = lesson) do
    try do
      qr_code = QRCode.create(lesson.access_code)
      {:ok, qr_code}
    rescue
      error -> {:error, error}
    end
  end

  @doc """
  Gera um QR Code como PNG para o código de acesso da aula.

  ## Examples

      iex> generate_qr_code_png(lesson)
      {:ok, png_binary}

      iex> generate_qr_code_png(lesson)
      {:error, reason}

  """
  def generate_qr_code_png(%Lesson{} = lesson) do
    case generate_qr_code(lesson) do
      {:ok, qr_code} ->
        try do
          png_binary = QRCode.render(qr_code)
          {:ok, png_binary}
        rescue
          error -> {:error, error}
        end

      error -> error
    end
  end
end
