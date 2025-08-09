defmodule SalaChatWeb.Router do
  use SalaChatWeb, :router

  pipeline :api do
    plug :accepts, ["json"]
    plug CORSPlug
  end

  pipeline :file_upload do
    plug :accepts, ["json", "multipart"]
    plug CORSPlug
  end

  scope "/api", SalaChatWeb do
    pipe_through :api

    # Usuários
    resources "/users", UserController, except: [:new, :edit]
    get "/users/role/:role", UserController, :by_role

    # Turmas
    resources "/classes", ClassController, except: [:new, :edit]

    # Aulas
    resources "/lessons", LessonController, except: [:new, :edit] do
      # Mensagens de uma aula específica
      resources "/messages", MessageController, except: [:new, :edit, :update]
      get "/messages/search", MessageController, :search
    end

    # Validação de acesso por código
    post "/lessons/validate", LessonController, :validate_access

    # Aulas ativas
    get "/lessons-active", LessonController, :active_lessons

    # QR Code para aula
    get "/lessons/:id/qr-code", LessonController, :qr_code
  end

  scope "/api", SalaChatWeb do
    pipe_through :file_upload

    # Upload de arquivos em mensagens
    post "/lessons/:lesson_id/messages/upload", MessageController, :create_with_files
  end

  # Outras rotas podem ser adicionadas aqui
end
