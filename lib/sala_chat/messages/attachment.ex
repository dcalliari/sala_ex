defmodule SalaChat.Messages.Attachment do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  @allowed_types ["image/jpeg", "image/png", "image/gif", "application/pdf"]
  @max_file_size 10 * 1024 * 1024 # 10MB

  schema "attachments" do
    field :file_url, :string
    field :file_type, :string
    field :file_name, :string
    field :file_size, :integer
    field :uploaded_at, :utc_datetime

    belongs_to :chat_message, SalaChat.Messages.ChatMessage

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(attachment, attrs) do
    attachment
    |> cast(attrs, [:file_url, :file_type, :file_name, :file_size, :uploaded_at, :chat_message_id])
    |> validate_required([:file_url, :file_type, :file_name, :file_size, :chat_message_id])
    |> validate_inclusion(:file_type, @allowed_types, message: "tipo de arquivo não permitido")
    |> validate_number(:file_size, greater_than: 0, less_than_or_equal_to: @max_file_size)
    |> validate_length(:file_name, min: 1, max: 255)
    |> put_uploaded_at()
    |> foreign_key_constraint(:chat_message_id)
  end

  defp put_uploaded_at(changeset) do
    if get_field(changeset, :uploaded_at) do
      changeset
    else
      put_change(changeset, :uploaded_at, DateTime.utc_now() |> DateTime.truncate(:second))
    end
  end

  @doc "Retorna os tipos de arquivo permitidos"
  def allowed_types, do: @allowed_types

  @doc "Retorna o tamanho máximo de arquivo em bytes"
  def max_file_size, do: @max_file_size

  @doc "Verifica se o tipo de arquivo é permitido"
  def valid_file_type?(file_type), do: file_type in @allowed_types

  @doc "Verifica se o tamanho do arquivo é válido"
  def valid_file_size?(size), do: size > 0 && size <= @max_file_size
end
