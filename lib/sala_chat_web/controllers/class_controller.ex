defmodule SalaChatWeb.ClassController do
  use SalaChatWeb, :controller

  alias SalaChat.Classes
  alias SalaChat.Classes.Class

  action_fallback SalaChatWeb.FallbackController

  def index(conn, _params) do
    classes = Classes.list_classes()
    render(conn, :index, classes: classes)
  end

  def create(conn, %{"class" => class_params}) do
    with {:ok, %Class{} = class} <- Classes.create_class(class_params) do
      conn
      |> put_status(:created)
      |> put_resp_header("location", ~p"/api/classes/#{class.id}")
      |> render(:show, class: class)
    end
  end

  def show(conn, %{"id" => id}) do
    with {:ok, class} <- Classes.get_class(id) do
      render(conn, :show, class: class)
    end
  end

  def update(conn, %{"id" => id, "class" => class_params}) do
    with {:ok, class} <- Classes.get_class(id),
         {:ok, %Class{} = class} <- Classes.update_class(class, class_params) do
      render(conn, :show, class: class)
    end
  end

  def delete(conn, %{"id" => id}) do
    with {:ok, class} <- Classes.get_class(id),
         {:ok, %Class{}} <- Classes.delete_class(class) do
      send_resp(conn, :no_content, "")
    end
  end
end
