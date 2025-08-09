defmodule SalaChat.Repo do
  use Ecto.Repo,
    otp_app: :sala_chat,
    adapter: Ecto.Adapters.Postgres
end
