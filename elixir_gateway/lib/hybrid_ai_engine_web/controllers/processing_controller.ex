defmodule HybridAiEngineWeb.ProcessingController do
  use HybridAiEngineWeb, :controller
  
  alias HybridAiEngine.PythonWorker
  
  require Logger

  @doc """
  Process multiple images in batch through Python workers.
  Expects multipart/form-data with image files.
  """
  def batch_process(conn, _params) do
    start_time = System.monotonic_time()
    
    case extract_uploaded_images(conn) do
      {:ok, [_ | _] = image_binaries} ->
        Logger.info("Processing batch of #{length(image_binaries)} images")
        
        case PythonWorker.process_batch(image_binaries) do
          {:ok, results} ->
            total_time = System.monotonic_time() - start_time
            
            response = Map.merge(results, %{
              "elixir_processing_time_ms" => System.convert_time_unit(total_time, :native, :millisecond),
              "hybrid_performance" => calculate_hybrid_metrics(results, total_time)
            })
            
            json(conn, response)
            
          {:error, reason} ->
            Logger.error("Batch processing failed: #{inspect(reason)}")
            
            conn
            |> put_status(:internal_server_error)
            |> json(%{error: "Processing failed", reason: inspect(reason)})
        end
        
      {:ok, []} ->
        conn
        |> put_status(:bad_request)
        |> json(%{error: "No images provided"})
        
      {:error, reason} ->
        Logger.error("Failed to extract images: #{inspect(reason)}")
        
        conn
        |> put_status(:bad_request)
        |> json(%{error: "Invalid request", reason: inspect(reason)})
    end
  end

  @doc """
  Process a single image through Python workers.
  Expects multipart/form-data with one image file.
  """
  def single_process(conn, _params) do
    start_time = System.monotonic_time()
    
    case extract_single_image(conn) do
      {:ok, image_binary} ->
        case PythonWorker.process_single(image_binary) do
          {:ok, result} ->
            total_time = System.monotonic_time() - start_time
            
            response = Map.merge(result, %{
              "elixir_processing_time_ms" => System.convert_time_unit(total_time, :native, :millisecond)
            })
            
            json(conn, response)
            
          {:error, reason} ->
            Logger.error("Single processing failed: #{inspect(reason)}")
            
            conn
            |> put_status(:internal_server_error)
            |> json(%{error: "Processing failed", reason: inspect(reason)})
        end
        
      {:error, reason} ->
        Logger.error("Failed to extract image: #{inspect(reason)}")
        
        conn
        |> put_status(:bad_request)
        |> json(%{error: "Invalid request", reason: inspect(reason)})
    end
  end

  # Private functions

  defp extract_uploaded_images(%Plug.Conn{params: params}) do
    case Map.get(params, "files") do
      files when is_list(files) ->
        binaries = 
          files
          |> Enum.map(&extract_file_binary/1)
          |> Enum.filter(&(&1 != nil))
          
        {:ok, binaries}
        
      %Plug.Upload{} = file ->
        case extract_file_binary(file) do
          nil -> {:error, :invalid_file}
          binary -> {:ok, [binary]}
        end
        
      _ ->
        {:error, :no_files}
    end
  end

  defp extract_single_image(%Plug.Conn{params: params}) do
    case Map.get(params, "file") do
      %Plug.Upload{} = file ->
        case extract_file_binary(file) do
          nil -> {:error, :invalid_file}
          binary -> {:ok, binary}
        end
        
      _ ->
        {:error, :no_file}
    end
  end

  defp extract_file_binary(%Plug.Upload{path: path, content_type: content_type}) do
    if String.starts_with?(content_type, "image/") do
      File.read!(path)
    else
      nil
    end
  end
  
  defp extract_file_binary(_), do: nil

  defp calculate_hybrid_metrics(%{"processing_time_seconds" => python_time}, elixir_time_nano) do
    elixir_time_seconds = System.convert_time_unit(elixir_time_nano, :native, :millisecond) / 1000
    total_time = elixir_time_seconds + python_time
    
    %{
      "python_time_seconds" => python_time,
      "elixir_time_seconds" => elixir_time_seconds,
      "total_hybrid_time_seconds" => total_time,
      "elixir_overhead_percent" => if(python_time > 0, do: (elixir_time_seconds / python_time) * 100, else: 0)
    }
  end
  
  defp calculate_hybrid_metrics(_, _), do: %{}
end