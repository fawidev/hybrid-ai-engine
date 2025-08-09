defmodule HybridAiEngineWeb.WorkerController do
  use HybridAiEngineWeb, :controller
  
  alias HybridAiEngine.PythonWorker
  
  require Logger

  @doc """
  Get health status from Python workers.
  """
  def health(conn, _params) do
    case PythonWorker.health_check() do
      {:ok, health_data} ->
        response = Map.merge(health_data, %{
          "elixir_gateway" => %{
            "status" => "healthy",
            "node" => Node.self(),
            "timestamp" => System.system_time(:second)
          }
        })
        
        json(conn, response)
        
      {:error, reason} ->
        Logger.error("Python worker health check failed: #{inspect(reason)}")
        
        conn
        |> put_status(:service_unavailable)
        |> json(%{
          "error" => "Python worker unavailable",
          "reason" => inspect(reason),
          "elixir_gateway" => %{
            "status" => "healthy",
            "node" => Node.self()
          }
        })
    end
  end

  @doc """
  Get metrics and capabilities from Python workers.
  """
  def metrics(conn, _params) do
    case PythonWorker.get_metrics() do
      {:ok, worker_metrics} ->
        elixir_metrics = %{
          "node" => Node.self(),
          "memory_mb" => :erlang.memory(:total) / (1024 * 1024),
          "process_count" => :erlang.system_info(:process_count),
          "uptime_seconds" => (:erlang.statistics(:wall_clock) |> elem(0)) / 1000
        }
        
        response = %{
          "python_worker" => worker_metrics,
          "elixir_gateway" => elixir_metrics,
          "hybrid_architecture" => %{
            "communication_protocol" => "HTTP/JSON",
            "processing_model" => "elixir_orchestration_python_execution",
            "scalability" => "horizontal_python_workers"
          }
        }
        
        json(conn, response)
        
      {:error, reason} ->
        Logger.error("Failed to get worker metrics: #{inspect(reason)}")
        
        conn
        |> put_status(:service_unavailable)
        |> json(%{error: "Worker metrics unavailable", reason: inspect(reason)})
    end
  end
end