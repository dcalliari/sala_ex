defmodule SalaChat.Messages do
  @moduledoc """
  Contexto para gerenciamento de mensagens e anexos.
  """

  import Ecto.Query, warn: false
  alias SalaChat.Repo
  alias SalaChat.Messages.{ChatMessage, Attachment}
  alias SalaChat.Lessons

  @doc """
  Retorna a lista de mensagens de uma aula, paginada.

  ## Examples

      iex> list_messages_by_lesson(lesson_id, page: 1, per_page: 20)
      %{messages: [%ChatMessage{}, ...], total_count: 100, page: 1, per_page: 20}

  """
  def list_messages_by_lesson(lesson_id, opts \\ []) do
    page = Keyword.get(opts, :page, 1)
    per_page = Keyword.get(opts, :per_page, 20)
    offset = (page - 1) * per_page

    base_query =
      ChatMessage
      |> where([m], m.lesson_id == ^lesson_id)
      |> preload([:user, :attachments])
      |> order_by([m], asc: m.sent_at)

    messages =
      base_query
      |> limit(^per_page)
      |> offset(^offset)
      |> Repo.all()

    total_count =
      base_query
      |> select([m], count(m.id))
      |> Repo.one()

    %{
      messages: messages,
      total_count: total_count,
      page: page,
      per_page: per_page,
      total_pages: ceil(total_count / per_page)
    }
  end

  @doc """
  Busca uma mensagem pelo ID.

  ## Examples

      iex> get_message("123")
      {:ok, %ChatMessage{}}

      iex> get_message("456")
      {:error, :not_found}

  """
  def get_message(id) do
    case ChatMessage |> preload([:user, :attachments]) |> Repo.get(id) do
      nil -> {:error, :not_found}
      message -> {:ok, message}
    end
  end

  @doc """
  Cria uma mensagem de chat.

  ## Examples

      iex> create_message(%{content: "Hello", lesson_id: lesson_id, user_id: user_id})
      {:ok, %ChatMessage{}}

      iex> create_message(%{content: "", lesson_id: nil, user_id: nil})
      {:error, %Ecto.Changeset{}}

  """
  def create_message(attrs \\ %{}) do
    case validate_message_creation(attrs) do
      :ok ->
        %ChatMessage{}
        |> ChatMessage.changeset(attrs)
        |> Repo.insert()
        |> case do
          {:ok, message} ->
            {:ok, Repo.preload(message, [:user, :attachments])}
          error -> error
        end

      error -> error
    end
  end

  @doc """
  Cria uma mensagem com anexos.

  ## Examples

      iex> create_message_with_attachments(%{content: "Hello", lesson_id: lesson_id, user_id: user_id}, [file1, file2])
      {:ok, %ChatMessage{}}

  """
  def create_message_with_attachments(message_attrs, files \\ []) do
    case validate_message_creation(message_attrs) do
      :ok ->
        Repo.transaction(fn ->
          with {:ok, message} <- create_message_without_validation(message_attrs),
               {:ok, _attachments} <- create_attachments_for_message(message, files) do
            Repo.preload(message, [:user, :attachments])
          else
            {:error, reason} -> Repo.rollback(reason)
          end
        end)

      error -> error
    end
  end

  defp create_message_without_validation(attrs) do
    %ChatMessage{}
    |> ChatMessage.changeset(attrs)
    |> Repo.insert()
  end

  defp validate_message_creation(%{lesson_id: lesson_id} = attrs) when not is_nil(lesson_id) do
    case Lessons.get_lesson(lesson_id) do
      {:ok, lesson} ->
        if SalaChat.Lessons.Lesson.active?(lesson) do
          validate_message_content(attrs)
        else
          {:error, :lesson_not_active}
        end

      {:error, :not_found} ->
        {:error, :lesson_not_found}
    end
  end

  defp validate_message_creation(_), do: {:error, :invalid_lesson}

  defp validate_message_content(%{content: content}) when is_binary(content) and content != "" do
    :ok
  end

  defp validate_message_content(_), do: {:error, :empty_content}

  @doc """
  Cria anexos para uma mensagem.

  ## Examples

      iex> create_attachments_for_message(message, [%{file: file, filename: "test.pdf"}])
      {:ok, [%Attachment{}, ...]}

  """
  def create_attachments_for_message(message, files) when is_list(files) do
    results = Enum.map(files, fn file_data ->
      create_attachment_for_message(message, file_data)
    end)

    case Enum.split_with(results, fn {status, _} -> status == :ok end) do
      {successes, []} ->
        {:ok, Enum.map(successes, fn {:ok, attachment} -> attachment end)}

      {_, errors} ->
        {:error, {:attachment_errors, errors}}
    end
  end

  def create_attachments_for_message(_, []), do: {:ok, []}

  defp create_attachment_for_message(message, %{file: file, filename: filename}) do
    with {:ok, file_url} <- upload_file(file, filename),
         file_type <- get_file_type(filename),
         file_size <- get_file_size(file),
         :ok <- validate_file(file_type, file_size) do

      %Attachment{}
      |> Attachment.changeset(%{
        file_url: file_url,
        file_type: file_type,
        file_name: filename,
        file_size: file_size,
        chat_message_id: message.id
      })
      |> Repo.insert()
    end
  end

  defp upload_file(file, filename) do
    # Aqui você implementaria o upload para um storage (local ou S3)
    # Por ora, vamos simular um upload local
    upload_dir = Path.join(["priv", "static", "uploads"])
    File.mkdir_p!(upload_dir)

    unique_filename = "#{UUID.uuid4()}_#{filename}"
    file_path = Path.join(upload_dir, unique_filename)

    case File.cp(file.path, file_path) do
      :ok -> {:ok, "/uploads/#{unique_filename}"}
      {:error, reason} -> {:error, {:upload_failed, reason}}
    end
  end

  defp get_file_type(filename) do
    case Path.extname(filename) |> String.downcase() do
      ".jpg" -> "image/jpeg"
      ".jpeg" -> "image/jpeg"
      ".png" -> "image/png"
      ".gif" -> "image/gif"
      ".pdf" -> "application/pdf"
      _ -> "application/octet-stream"
    end
  end

  defp get_file_size(%{size: size}), do: size
  defp get_file_size(file) when is_binary(file), do: byte_size(file)
  defp get_file_size(_), do: 0

  defp validate_file(file_type, file_size) do
    cond do
      not Attachment.valid_file_type?(file_type) ->
        {:error, :invalid_file_type}

      not Attachment.valid_file_size?(file_size) ->
        {:error, :file_too_large}

      true ->
        :ok
    end
  end

  @doc """
  Deleta uma mensagem.

  ## Examples

      iex> delete_message(message)
      {:ok, %ChatMessage{}}

      iex> delete_message(message)
      {:error, %Ecto.Changeset{}}

  """
  def delete_message(%ChatMessage{} = message) do
    # Deletar arquivos associados antes de deletar a mensagem
    with :ok <- delete_message_files(message) do
      Repo.delete(message)
    end
  end

  defp delete_message_files(message) do
    message = Repo.preload(message, :attachments)

    Enum.each(message.attachments, fn attachment ->
      file_path = Path.join(["priv", "static", attachment.file_url])
      File.rm(file_path)
    end)

    :ok
  end

  @doc """
  Busca mensagens por filtros.

  ## Examples

      iex> search_messages(lesson_id, %{user_id: user_id, from_date: date})
      [%ChatMessage{}, ...]

  """
  def search_messages(lesson_id, filters \\ %{}) do
    query =
      ChatMessage
      |> where([m], m.lesson_id == ^lesson_id)
      |> preload([:user, :attachments])

    query = apply_search_filters(query, filters)

    query
    |> order_by([m], asc: m.sent_at)
    |> Repo.all()
  end

  defp apply_search_filters(query, filters) do
    Enum.reduce(filters, query, fn {key, value}, acc ->
      case key do
        :user_id when not is_nil(value) ->
          where(acc, [m], m.user_id == ^value)

        :from_date when not is_nil(value) ->
          where(acc, [m], m.sent_at >= ^value)

        :to_date when not is_nil(value) ->
          where(acc, [m], m.sent_at <= ^value)

        :content when is_binary(value) and value != "" ->
          where(acc, [m], ilike(m.content, ^"%#{value}%"))

        _ ->
          acc
      end
    end)
  end
end
