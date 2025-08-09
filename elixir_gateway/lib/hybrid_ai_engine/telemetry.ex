defmodule HybridAiEngine.Telemetry do
  @moduledoc """
  Telemetry events for performance monitoring and metrics collection.
  """

  @doc """
  Emit telemetry for batch processing operations.
  """
  def emit_batch_processing(image_count, processing_time) do
    :telemetry.execute(
      [:hybrid_ai_engine, :python_worker, :batch_processing],
      %{
        duration: processing_time,
        count: image_count,
        throughput: calculate_throughput(image_count, processing_time)
      },
      %{operation: :batch}
    )
  end

  @doc """
  Emit telemetry for single image processing operations.
  """
  def emit_single_processing(processing_time) do
    :telemetry.execute(
      [:hybrid_ai_engine, :python_worker, :single_processing],
      %{duration: processing_time},
      %{operation: :single}
    )
  end

  @doc """
  Emit telemetry for upload operations.
  """
  def emit_upload(file_count, total_size) do
    :telemetry.execute(
      [:hybrid_ai_engine, :uploads, :completed],
      %{count: file_count, size: total_size},
      %{}
    )
  end

  defp calculate_throughput(count, time_nano) do
    time_seconds = time_nano / 1_000_000_000
    if time_seconds > 0, do: count / time_seconds, else: 0
  end
end