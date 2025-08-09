defmodule HybridAiEngine.Repo do
  use Ecto.Repo,
    otp_app: :hybrid_ai_engine,
    adapter: Ecto.Adapters.Postgres
end
