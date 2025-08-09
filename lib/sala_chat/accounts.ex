defmodule SalaChat.Accounts do
  @moduledoc """
  Contexto para gerenciamento de usuários.
  """

  import Ecto.Query, warn: false
  alias SalaChat.Repo
  alias SalaChat.Accounts.User

  @doc """
  Retorna a lista de usuários.

  ## Examples

      iex> list_users()
      [%User{}, ...]

  """
  def list_users do
    Repo.all(User)
  end

  @doc """
  Retorna a lista de usuários por role.

  ## Examples

      iex> list_users_by_role(:professor)
      [%User{}, ...]

  """
  def list_users_by_role(role) when role in [:aluno, :professor] do
    User
    |> where([u], u.role == ^role)
    |> Repo.all()
  end

  @doc """
  Busca um usuário pelo ID.

  Raises `Ecto.NoResultsError` if the User does not exist.

  ## Examples

      iex> get_user!(123)
      %User{}

      iex> get_user!(456)
      ** (Ecto.NoResultsError)

  """
  def get_user!(id), do: Repo.get!(User, id)

  @doc """
  Busca um usuário pelo ID.

  ## Examples

      iex> get_user("123")
      {:ok, %User{}}

      iex> get_user("456")
      {:error, :not_found}

  """
  def get_user(id) do
    case Repo.get(User, id) do
      nil -> {:error, :not_found}
      user -> {:ok, user}
    end
  end

  @doc """
  Busca um usuário pelo email.

  ## Examples

      iex> get_user_by_email("user@example.com")
      {:ok, %User{}}

      iex> get_user_by_email("nonexistent@example.com")
      {:error, :not_found}

  """
  def get_user_by_email(email) do
    case Repo.get_by(User, email: email) do
      nil -> {:error, :not_found}
      user -> {:ok, user}
    end
  end

  @doc """
  Cria um usuário.

  ## Examples

      iex> create_user(%{field: value})
      {:ok, %User{}}

      iex> create_user(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_user(attrs \\ %{}) do
    %User{}
    |> User.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Atualiza um usuário.

  ## Examples

      iex> update_user(user, %{field: new_value})
      {:ok, %User{}}

      iex> update_user(user, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_user(%User{} = user, attrs) do
    user
    |> User.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deleta um usuário.

  ## Examples

      iex> delete_user(user)
      {:ok, %User{}}

      iex> delete_user(user)
      {:error, %Ecto.Changeset{}}

  """
  def delete_user(%User{} = user) do
    Repo.delete(user)
  end

  @doc """
  Retorna um %Ecto.Changeset{} para rastrear mudanças de usuário.

  ## Examples

      iex> change_user(user)
      %Ecto.Changeset{data: %User{}}

  """
  def change_user(%User{} = user, attrs \\ %{}) do
    User.changeset(user, attrs)
  end
end
