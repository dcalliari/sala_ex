defmodule SalaChatWeb.MessageJSON do
  alias SalaChat.Messages.{ChatMessage, Attachment}

  @doc """
  Renders a list of messages.
  """
  def index(%{messages: messages}) do
    %{data: for(message <- messages, do: data(message))}
  end

  @doc """
  Renders a single message.
  """
  def show(%{message: message}) do
    %{data: data(message)}
  end

  defp data(%ChatMessage{} = message) do
    base_data = %{
      id: message.id,
      content: message.content,
      sent_at: message.sent_at,
      lesson_id: message.lesson_id,
      user_id: message.user_id,
      created_at: message.inserted_at,
      updated_at: message.updated_at
    }

    base_data
    |> maybe_add_user(message.user)
    |> maybe_add_attachments(message.attachments)
  end

  defp maybe_add_user(data, %Ecto.Association.NotLoaded{}), do: data
  defp maybe_add_user(data, nil), do: data
  defp maybe_add_user(data, user) do
    Map.put(data, :user, %{
      id: user.id,
      name: user.name,
      role: user.role
    })
  end

  defp maybe_add_attachments(data, %Ecto.Association.NotLoaded{}), do: data
  defp maybe_add_attachments(data, []), do: Map.put(data, :attachments, [])
  defp maybe_add_attachments(data, attachments) when is_list(attachments) do
    Map.put(data, :attachments, Enum.map(attachments, &attachment_data/1))
  end

  defp attachment_data(%Attachment{} = attachment) do
    %{
      id: attachment.id,
      file_url: attachment.file_url,
      file_type: attachment.file_type,
      file_name: attachment.file_name,
      file_size: attachment.file_size,
      uploaded_at: attachment.uploaded_at
    }
  end
end
