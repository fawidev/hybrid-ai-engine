defmodule HybridAiEngine.PythonWorker do
  @moduledoc """
  HTTP client for communicating with Python AI workers.
  Handles image processing requests and performance monitoring.
  """

  require Logger
  alias HybridAiEngine.Telemetry

  @base_url "http://localhost:8000"
  @timeout 30_000

  @doc """
  Process a batch of images through the Python worker.
  
  Returns {:ok, results} or {:error, reason}
  """
  @spec process_batch(list(binary())) :: {:ok, map()} | {:error, any()}
  def process_batch(image_binaries) when is_list(image_binaries) do
    start_time = System.monotonic_time()
    
    try do
      multipart_data = build_multipart_data(image_binaries)
      
      response = 
        Req.post!(
          "#{@base_url}/process/batch",
          multipart: multipart_data,
          receive_timeout: @timeout
        )

      processing_time = System.monotonic_time() - start_time
      
      Telemetry.emit_batch_processing(length(image_binaries), processing_time)
      
      case response.status do
        200 ->
          Logger.info("Batch processed: #{length(image_binaries)} images")
          {:ok, response.body}
        
        status ->
          Logger.error("Python worker error: #{status} - #{inspect(response.body)}")
          {:error, {:http_error, status, response.body}}
      end
      
    rescue
      error ->
        Logger.error("Python worker request failed: #{inspect(error)}")
        {:error, {:request_failed, error}}
    end
  end

  @doc """
  Process a single image through the Python worker.
  """
  @spec process_single(binary()) :: {:ok, map()} | {:error, any()}
  def process_single(image_binary) do
    start_time = System.monotonic_time()
    
    try do
      multipart_data = [
        {"file", image_binary, filename: "image.jpg", content_type: "image/jpeg"}
      ]
      
      response = 
        Req.post!(
          "#{@base_url}/process/single", 
          multipart: multipart_data,
          receive_timeout: @timeout
        )

      processing_time = System.monotonic_time() - start_time
      
      Telemetry.emit_single_processing(processing_time)
      
      case response.status do
        200 ->
          {:ok, response.body}
        
        status ->
          Logger.error("Python worker error: #{status} - #{inspect(response.body)}")
          {:error, {:http_error, status, response.body}}
      end
      
    rescue
      error ->
        Logger.error("Python worker request failed: #{inspect(error)}")
        {:error, {:request_failed, error}}
    end
  end

  @doc """
  Get health status and metrics from Python worker.
  """
  @spec health_check() :: {:ok, map()} | {:error, any()}
  def health_check do
    try do
      response = Req.get!("#{@base_url}/health", receive_timeout: 5_000)
      
      case response.status do
        200 -> {:ok, response.body}
        status -> {:error, {:http_error, status}}
      end
    rescue
      error -> {:error, {:connection_failed, error}}
    end
  end

  @doc """
  Get worker metrics and capabilities.
  """
  @spec get_metrics() :: {:ok, map()} | {:error, any()}
  def get_metrics do
    try do
      response = Req.get!("#{@base_url}/metrics", receive_timeout: 5_000)
      
      case response.status do
        200 -> {:ok, response.body}
        status -> {:error, {:http_error, status}}
      end
    rescue
      error -> {:error, {:connection_failed, error}}
    end
  end

  # Private functions

  defp build_multipart_data(image_binaries) do
    image_binaries
    |> Enum.with_index()
    |> Enum.map(fn {binary, index} ->
      {"files", binary, filename: "image_#{index}.jpg", content_type: "image/jpeg"}
    end)
  end
end