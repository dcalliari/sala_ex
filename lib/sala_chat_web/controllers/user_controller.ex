defmodule SalaChatWeb.UserController do
  use SalaChatWeb, :controller

  alias SalaChat.Accounts
  alias SalaChat.Accounts.User

  action_fallback SalaChatWeb.FallbackController

  def index(conn, _params) do
    users = Accounts.list_users()
    render(conn, :index, users: users)
  end

  def create(conn, %{"user" => user_params}) do
    with {:ok, %User{} = user} <- Accounts.create_user(user_params) do
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/users/#{user.id}")
      |> render(:show, user: user)
    end
  end

  def show(conn, %{"id" => id}) do
    with {:ok, user} <- Accounts.get_user(id) do
      render(conn, :show, user: user)
    end
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    with {:ok, user} <- Accounts.get_user(id),
         {:ok, %User{} = user} <- Accounts.update_user(user, user_params) do
      render(conn, :show, user: user)
    end
  end

  def delete(conn, %{"id" => id}) do
    with {:ok, user} <- Accounts.get_user(id),
         {:ok, %User{}} <- Accounts.delete_user(user) do
      send_resp(conn, :no_content, "")
    end
  end

  def by_role(conn, %{"role" => role}) do
    case role do
      role_str when role_str in ["aluno", "professor"] ->
        role_atom = String.to_existing_atom(role_str)
        users = Accounts.list_users_by_role(role_atom)
        render(conn, :index, users: users)

      _ ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: "Role deve ser 'aluno' ou 'professor'"})
    end
  end
end
