defmodule SalaChatWeb.MessageController do
  use SalaChatWeb, :controller

  alias SalaChat.Messages
  alias SalaChat.Messages.ChatMessage

  action_fallback SalaChatWeb.FallbackController

  def index(conn, %{"lesson_id" => lesson_id} = params) do
    page = Map.get(params, "page", "1") |> String.to_integer()
    per_page = Map.get(params, "per_page", "20") |> String.to_integer()

    result = Messages.list_messages_by_lesson(lesson_id, page: page, per_page: per_page)

    conn
    |> put_resp_header("x-total-count", to_string(result.total_count))
    |> put_resp_header("x-total-pages", to_string(result.total_pages))
    |> put_resp_header("x-current-page", to_string(result.page))
    |> render(:index, messages: result.messages)
  end

  def create(conn, %{"lesson_id" => lesson_id, "message" => message_params}) do
    message_params = Map.put(message_params, "lesson_id", lesson_id)

    with {:ok, %ChatMessage{} = message} <- Messages.create_message(message_params) do
      # Broadcast para o canal Phoenix
      SalaChatWeb.Endpoint.broadcast(
        "lesson:#{lesson_id}",
        "new_message",
        SalaChatWeb.MessageJSON.show(%{message: message}).data
      )

      conn
      |> put_status(:created)
      |> render(:show, message: message)
    end
  end

  def create_with_files(conn, %{"lesson_id" => lesson_id, "message" => message_params} = params) do
    message_params = Map.put(message_params, "lesson_id", lesson_id)
    files = Map.get(params, "files", [])

    # Converter uploads do Phoenix para formato esperado
    processed_files = Enum.map(files, fn upload ->
      %{file: upload, filename: upload.filename}
    end)

    with {:ok, %ChatMessage{} = message} <- Messages.create_message_with_attachments(message_params, processed_files) do
      # Broadcast para o canal Phoenix
      SalaChatWeb.Endpoint.broadcast(
        "lesson:#{lesson_id}",
        "new_message",
        SalaChatWeb.MessageJSON.show(%{message: message}).data
      )

      conn
      |> put_status(:created)
      |> render(:show, message: message)
    end
  end

  def show(conn, %{"id" => id}) do
    with {:ok, message} <- Messages.get_message(id) do
      render(conn, :show, message: message)
    end
  end

  def delete(conn, %{"id" => id}) do
    with {:ok, message} <- Messages.get_message(id),
         {:ok, %ChatMessage{}} <- Messages.delete_message(message) do

      # Broadcast para o canal Phoenix
      SalaChatWeb.Endpoint.broadcast(
        "lesson:#{message.lesson_id}",
        "message_deleted",
        %{message_id: id}
      )

      send_resp(conn, :no_content, "")
    end
  end

  def search(conn, %{"lesson_id" => lesson_id} = params) do
    filters = %{}
    |> maybe_put_filter(:user_id, params["user_id"])
    |> maybe_put_filter(:from_date, parse_datetime(params["from_date"]))
    |> maybe_put_filter(:to_date, parse_datetime(params["to_date"]))
    |> maybe_put_filter(:content, params["content"])

    messages = Messages.search_messages(lesson_id, filters)
    render(conn, :index, messages: messages)
  end

  defp maybe_put_filter(filters, _key, nil), do: filters
  defp maybe_put_filter(filters, _key, ""), do: filters
  defp maybe_put_filter(filters, key, value), do: Map.put(filters, key, value)

  defp parse_datetime(nil), do: nil
  defp parse_datetime(""), do: nil
  defp parse_datetime(datetime_string) do
    case DateTime.from_iso8601(datetime_string) do
      {:ok, datetime, _} -> datetime
      {:error, _} -> nil
    end
  end
end
