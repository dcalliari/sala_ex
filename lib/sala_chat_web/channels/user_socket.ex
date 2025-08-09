defmodule SalaChatWeb.UserSocket do
  use Phoenix.Socket

  # Um canal para cada aula
  channel "lesson:*", SalaChatWeb.LessonChannel

  @impl true
  def connect(_params, socket, _connect_info) do
    # Por simplicidade, não vamos fazer autenticação no socket
    # A autenticação será feita no momento do join do canal
    {:ok, socket}
  end

  @impl true
  def id(_socket), do: nil
end
