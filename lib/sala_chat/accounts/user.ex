defmodule SalaChat.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  @primary_key {:id, :binary_id, autogenerate: true}
  @foreign_key_type :binary_id

  @roles [:aluno, :professor]

  schema "users" do
    field :name, :string
    field :email, :string
    field :role, Ecto.Enum, values: @roles

    has_many :chat_messages, SalaChat.Messages.ChatMessage

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(user, attrs) do
    user
    |> cast(attrs, [:name, :email, :role])
    |> validate_required([:name, :role])
    |> validate_inclusion(:role, @roles)
    |> validate_format(:email, ~r/@/, message: "deve ter um formato válido")
    |> validate_length(:name, min: 2, max: 100)
  end

  @doc "Retorna os roles disponíveis"
  def roles, do: @roles
end
