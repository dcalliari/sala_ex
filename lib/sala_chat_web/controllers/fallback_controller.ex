defmodule SalaChatWeb.FallbackController do
  @moduledoc """
  Controller fallback para tratar diferentes tipos de erro.
  """

  use SalaChatWeb, :controller

  # This clause handles errors returned by Ecto's insert/update/delete.
  def call(conn, {:error, %Ecto.Changeset{} = changeset}) do
    conn
    |> put_status(:unprocessable_entity)
    |> put_view(json: SalaChatWeb.ChangesetJSON)
    |> render(:error, changeset: changeset)
  end

  # This clause is an example of how to handle resources that cannot be found.
  def call(conn, {:error, :not_found}) do
    conn
    |> put_status(:not_found)
    |> put_view(json: SalaChatWeb.ErrorJSON)
    |> render(:"404")
  end

  # Errors específicos do domínio da aplicação
  def call(conn, {:error, :lesson_not_active}) do
    conn
    |> put_status(:forbidden)
    |> json(%{error: "A aula não está ativa no momento"})
  end

  def call(conn, {:error, :lesson_not_found}) do
    conn
    |> put_status(:not_found)
    |> json(%{error: "Aula não encontrada"})
  end

  def call(conn, {:error, :invalid_lesson}) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "ID da aula é obrigatório"})
  end

  def call(conn, {:error, :empty_content}) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Mensagem deve ter conteúdo ou anexos"})
  end

  def call(conn, {:error, :invalid_file_type}) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Tipo de arquivo não permitido"})
  end

  def call(conn, {:error, :file_too_large}) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: "Arquivo muito grande (máximo 10MB)"})
  end

  def call(conn, {:error, {:attachment_errors, errors}}) do
    error_messages = Enum.map(errors, fn {:error, reason} ->
      case reason do
        {:upload_failed, _} -> "Falha no upload do arquivo"
        :invalid_file_type -> "Tipo de arquivo não permitido"
        :file_too_large -> "Arquivo muito grande"
        _ -> "Erro no processamento do arquivo"
      end
    end)

    conn
    |> put_status(:bad_request)
    |> json(%{error: "Erro nos anexos", details: error_messages})
  end

  # Fallback genérico
  def call(conn, {:error, reason}) when is_binary(reason) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: reason})
  end

  def call(conn, {:error, reason}) when is_atom(reason) do
    conn
    |> put_status(:bad_request)
    |> json(%{error: Atom.to_string(reason)})
  end
end
