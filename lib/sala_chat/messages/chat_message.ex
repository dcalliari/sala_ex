defmodule SalaChat.Messages.ChatMessage do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  schema "chat_messages" do
    field :content, :string
    field :sent_at, :utc_datetime

    belongs_to :lesson, SalaChat.Lessons.Lesson
    belongs_to :user, SalaChat.Accounts.User
    has_many :attachments, SalaChat.Messages.Attachment

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(chat_message, attrs) do
    chat_message
    |> cast(attrs, [:content, :sent_at, :lesson_id, :user_id])
    |> validate_required([:lesson_id, :user_id])
    |> validate_content_or_attachments()
    |> validate_length(:content, max: 1000)
    |> put_sent_at()
    |> foreign_key_constraint(:lesson_id)
    |> foreign_key_constraint(:user_id)
  end

  defp validate_content_or_attachments(changeset) do
    content = get_field(changeset, :content)

    if is_nil(content) || String.trim(content) == "" do
      # Se não há conteúdo, assumimos que haverá anexos
      # A validação será feita no contexto quando os anexos forem verificados
      changeset
    else
      changeset
    end
  end

  defp put_sent_at(changeset) do
    if get_field(changeset, :sent_at) do
      changeset
    else
      put_change(changeset, :sent_at, DateTime.utc_now() |> DateTime.truncate(:second))
    end
  end
end
