defmodule SalaChat.Lessons.Lesson do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "lessons" do
    field :title, :string
    field :start_time, :utc_datetime
    field :end_time, :utc_datetime
    field :access_code, :string

    belongs_to :class, SalaChat.Classes.Class
    has_many :chat_messages, SalaChat.Messages.ChatMessage

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(lesson, attrs) do
    lesson
    |> cast(attrs, [:title, :start_time, :end_time, :access_code, :class_id])
    |> validate_required([:title, :start_time, :end_time, :class_id])
    |> validate_length(:title, min: 2, max: 200)
    |> validate_time_range()
    |> generate_access_code()
    |> unique_constraint(:access_code, message: "código de acesso deve ser único")
  end

  defp validate_time_range(changeset) do
    start_time = get_field(changeset, :start_time)
    end_time = get_field(changeset, :end_time)

    if start_time && end_time && DateTime.compare(start_time, end_time) != :lt do
      add_error(changeset, :end_time, "deve ser posterior ao horário de início")
    else
      changeset
    end
  end

  defp generate_access_code(changeset) do
    if get_field(changeset, :access_code) do
      changeset
    else
      put_change(changeset, :access_code, generate_unique_code())
    end
  end

  defp generate_unique_code do
    UUID.uuid4() |> String.slice(0, 8) |> String.upcase()
  end

  @doc "Verifica se a aula está ativa no momento"
  def active?(lesson) do
    now = DateTime.utc_now()
    DateTime.compare(lesson.start_time, now) != :gt &&
      DateTime.compare(now, lesson.end_time) != :gt
  end

  @doc "Verifica se a aula já terminou"
  def finished?(lesson) do
    now = DateTime.utc_now()
    DateTime.compare(now, lesson.end_time) == :gt
  end
end
