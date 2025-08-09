defmodule SalaChatWeb.LessonChannel do
  use SalaChatWeb, :channel

  alias SalaChat.{Lessons, Messages, Accounts}

  @impl true
  def join("lesson:" <> lesson_id, %{"access_code" => access_code, "user" => user_params}, socket) do
    case validate_access(access_code) do
      {:ok, lesson} when lesson.id == lesson_id ->
        case create_or_get_user(user_params) do
          {:ok, user} ->
            socket =
              socket
              |> assign(:lesson, lesson)
              |> assign(:user, user)
              |> assign(:lesson_id, lesson_id)

            send(self(), :after_join)
            {:ok, socket}

          {:error, reason} ->
            {:error, %{reason: "Erro ao criar usuário: #{inspect(reason)}"}}
        end

      {:ok, _other_lesson} ->
        {:error, %{reason: "Código de acesso não corresponde à aula"}}

      {:error, :invalid_code} ->
        {:error, %{reason: "Código de acesso inválido"}}

      {:error, :lesson_not_active} ->
        {:error, %{reason: "Aula não está ativa no momento"}}
    end
  end

  def join("lesson:" <> _lesson_id, _params, _socket) do
    {:error, %{reason: "Parâmetros de acesso obrigatórios: access_code e user"}}
  end

  @impl true
  def handle_info(:after_join, socket) do
    lesson = socket.assigns.lesson
    user = socket.assigns.user

    # Notificar outros usuários sobre nova conexão
    broadcast(socket, "user_joined", %{
      user: %{
        id: user.id,
        name: user.name,
        role: user.role
      }
    })

    # Verificar se a aula ainda está ativa periodicamente
    schedule_lesson_check()

    {:noreply, socket}
  end

  @impl true
  def handle_info(:check_lesson_status, socket) do
    lesson = socket.assigns.lesson

    if Lessons.Lesson.active?(lesson) do
      # Aula ainda ativa, agendar próxima verificação
      schedule_lesson_check()
      {:noreply, socket}
    else
      # Aula terminou, desconectar usuários
      push(socket, "lesson_ended", %{message: "A aula foi encerrada"})
      {:stop, :normal, socket}
    end
  end

  @impl true
  def handle_in("new_message", %{"content" => content}, socket) do
    %{lesson: lesson, user: user} = socket.assigns

    if Lessons.Lesson.active?(lesson) do
      message_params = %{
        content: content,
        lesson_id: lesson.id,
        user_id: user.id
      }

      case Messages.create_message(message_params) do
        {:ok, message} ->
          broadcast(socket, "new_message", %{
            message: %{
              id: message.id,
              content: message.content,
              sent_at: message.sent_at,
              user: %{
                id: user.id,
                name: user.name,
                role: user.role
              }
            }
          })

          {:reply, :ok, socket}

        {:error, reason} ->
          {:reply, {:error, %{reason: "Erro ao enviar mensagem: #{inspect(reason)}"}}, socket}
      end
    else
      {:reply, {:error, %{reason: "Aula não está mais ativa"}}, socket}
    end
  end

  @impl true
  def handle_in("typing", %{"typing" => typing}, socket) do
    user = socket.assigns.user

    broadcast_from(socket, "user_typing", %{
      user_id: user.id,
      user_name: user.name,
      typing: typing
    })

    {:noreply, socket}
  end

  @impl true
  def handle_in("ping", _payload, socket) do
    {:reply, {:ok, %{response: "pong"}}, socket}
  end

  @impl true
  def terminate(reason, socket) do
    user = socket.assigns[:user]

    if user do
      broadcast(socket, "user_left", %{
        user: %{
          id: user.id,
          name: user.name,
          role: user.role
        }
      })
    end

    :ok
  end

  # Funções privadas

  defp validate_access(access_code) do
    Lessons.validate_lesson_access(access_code)
  end

  defp create_or_get_user(%{"name" => name, "role" => role} = user_params)
       when role in ["aluno", "professor"] do

    user_attrs = %{
      name: name,
      role: String.to_existing_atom(role),
      email: Map.get(user_params, "email")
    }

    # Para simplificar, vamos sempre criar um novo usuário
    # Em um sistema real, você pode querer verificar se o usuário já existe
    Accounts.create_user(user_attrs)
  end

  defp create_or_get_user(_), do: {:error, "Parâmetros de usuário inválidos"}

  defp schedule_lesson_check do
    # Verificar a cada 30 segundos se a aula ainda está ativa
    Process.send_after(self(), :check_lesson_status, 30_000)
  end
end
