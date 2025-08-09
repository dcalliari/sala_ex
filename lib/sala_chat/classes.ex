defmodule SalaChat.Classes do
  @moduledoc """
  Contexto para gerenciamento de turmas.
  """

  import Ecto.Query, warn: false
  alias SalaChat.Repo
  alias SalaChat.Classes.Class

  @doc """
  Retorna a lista de turmas.

  ## Examples

      iex> list_classes()
      [%Class{}, ...]

  """
  def list_classes do
    Repo.all(Class)
  end

  @doc """
  Busca uma turma pelo ID.

  Raises `Ecto.NoResultsError` if the Class does not exist.

  ## Examples

      iex> get_class!(123)
      %Class{}

      iex> get_class!(456)
      ** (Ecto.NoResultsError)

  """
  def get_class!(id), do: Repo.get!(Class, id)

  @doc """
  Busca uma turma pelo ID.

  ## Examples

      iex> get_class("123")
      {:ok, %Class{}}

      iex> get_class("456")
      {:error, :not_found}

  """
  def get_class(id) do
    case Repo.get(Class, id) do
      nil -> {:error, :not_found}
      class -> {:ok, class}
    end
  end

  @doc """
  Busca uma turma pelo nome.

  ## Examples

      iex> get_class_by_name("Comp 101")
      {:ok, %Class{}}

      iex> get_class_by_name("Nonexistent")
      {:error, :not_found}

  """
  def get_class_by_name(name) do
    case Repo.get_by(Class, name: name) do
      nil -> {:error, :not_found}
      class -> {:ok, class}
    end
  end

  @doc """
  Cria uma turma.

  ## Examples

      iex> create_class(%{field: value})
      {:ok, %Class{}}

      iex> create_class(%{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def create_class(attrs \\ %{}) do
    %Class{}
    |> Class.changeset(attrs)
    |> Repo.insert()
  end

  @doc """
  Atualiza uma turma.

  ## Examples

      iex> update_class(class, %{field: new_value})
      {:ok, %Class{}}

      iex> update_class(class, %{field: bad_value})
      {:error, %Ecto.Changeset{}}

  """
  def update_class(%Class{} = class, attrs) do
    class
    |> Class.changeset(attrs)
    |> Repo.update()
  end

  @doc """
  Deleta uma turma.

  ## Examples

      iex> delete_class(class)
      {:ok, %Class{}}

      iex> delete_class(class)
      {:error, %Ecto.Changeset{}}

  """
  def delete_class(%Class{} = class) do
    Repo.delete(class)
  end

  @doc """
  Retorna um %Ecto.Changeset{} para rastrear mudanças de turma.

  ## Examples

      iex> change_class(class)
      %Ecto.Changeset{data: %Class{}}

  """
  def change_class(%Class{} = class, attrs \\ %{}) do
    Class.changeset(class, attrs)
  end
end
