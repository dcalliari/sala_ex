defmodule SalaChatWeb.Endpoint do
  use Phoenix.Endpoint, otp_app: :sala_chat

  # WebSocket para chat em tempo real
  socket "/socket", SalaChatWeb.UserSocket,
    websocket: true,
    longpoll: false

  # The session will be stored in the cookie and signed,
  # this means its contents can be read but not tampered with.
  # Set :encryption_salt if you would also like to encrypt it.
  @session_options [
    store: :cookie,
    key: "_sala_chat_key",
    signing_salt: "T1fRXlcx",
    same_site: "Lax"
  ]

  # socket "/live", Phoenix.LiveView.Socket,
  #   websocket: [connect_info: [session: @session_options]],
  #   longpoll: [connect_info: [session: @session_options]]

  # Serve at "/" the static files from "priv/static" directory.
  #
  # You should set gzip to true if you are running phx.digest
  # when deploying your static files in production.
  plug Plug.Static,
    at: "/",
    from: :sala_chat,
    gzip: false,
    only: SalaChatWeb.static_paths()

  # Code reloading can be explicitly enabled under the
  # :code_reloader configuration of your endpoint.
  if code_reloading? do
    plug Phoenix.CodeReloader
  end

  plug Plug.RequestId
  plug Plug.Telemetry, event_prefix: [:phoenix, :endpoint]

  plug Plug.Parsers,
    parsers: [:urlencoded, :multipart, :json],
    pass: ["*/*"],
    json_decoder: Phoenix.json_library(),
    length: 100_000_000  # 100MB para uploads

  plug Plug.MethodOverride
  plug Plug.Head
  plug Plug.Session, @session_options
  plug SalaChatWeb.Router
end
