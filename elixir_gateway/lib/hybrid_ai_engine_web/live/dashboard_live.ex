defmodule HybridAiEngineWeb.DashboardLive do
  use HybridAiEngineWeb, :live_view
  
  alias HybridAiEngine.PythonWorker
  
  require Logger

  @impl true
  def mount(_params, _session, socket) do
    if connected?(socket) do
      :timer.send_interval(2000, self(), :update_metrics)
    end

    socket =
      socket
      |> assign(:worker_status, "checking...")
      |> assign(:worker_metrics, %{})
      |> assign(:processing_stats, %{
        total_processed: 0,
        avg_processing_time: 0,
        current_throughput: 0
      })
      |> assign(:page_title, "Hybrid AI Engine Dashboard")

    {:ok, socket}
  end

  @impl true
  def handle_info(:update_metrics, socket) do
    socket = 
      socket
      |> update_worker_status()
      |> update_worker_metrics()

    {:noreply, socket}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div class="min-h-screen bg-gray-100 p-6">
      <div class="max-w-7xl mx-auto">
        <div class="mb-8">
          <h1 class="text-3xl font-bold text-gray-900">Hybrid AI Engine</h1>
          <p class="text-gray-600 mt-2">Real-time performance monitoring dashboard</p>
        </div>
        
        <!-- Status Cards -->
        <div class="grid grid-cols-1 md:grid-cols-3 gap-6 mb-8">
          <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
              <div class="p-2 rounded-md bg-green-100">
                <svg class="w-6 h-6 text-green-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9 12l2 2 4-4m6 2a9 9 0 11-18 0 9 9 0 0118 0z" />
                </svg>
              </div>
              <div class="ml-4">
                <p class="text-sm font-medium text-gray-600">Python Worker</p>
                <p class="text-2xl font-semibold text-gray-900"><%= @worker_status %></p>
              </div>
            </div>
          </div>
          
          <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
              <div class="p-2 rounded-md bg-blue-100">
                <svg class="w-6 h-6 text-blue-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M13 10V3L4 14h7v7l9-11h-7z" />
                </svg>
              </div>
              <div class="ml-4">
                <p class="text-sm font-medium text-gray-600">Throughput</p>
                <p class="text-2xl font-semibold text-gray-900"><%= @processing_stats.current_throughput %> img/s</p>
              </div>
            </div>
          </div>
          
          <div class="bg-white rounded-lg shadow p-6">
            <div class="flex items-center">
              <div class="p-2 rounded-md bg-purple-100">
                <svg class="w-6 h-6 text-purple-600" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                  <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M12 8v4l3 3m6-3a9 9 0 11-18 0 9 9 0 0118 0z" />
                </svg>
              </div>
              <div class="ml-4">
                <p class="text-sm font-medium text-gray-600">Avg Processing</p>
                <p class="text-2xl font-semibold text-gray-900"><%= @processing_stats.avg_processing_time %>ms</p>
              </div>
            </div>
          </div>
        </div>
        
        <!-- Worker Details -->
        <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
          <div class="bg-white rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200">
              <h3 class="text-lg font-medium text-gray-900">Worker Capabilities</h3>
            </div>
            <div class="p-6">
              <%= if Map.get(@worker_metrics, "capabilities") do %>
                <ul class="space-y-2">
                  <%= for capability <- @worker_metrics["capabilities"] do %>
                    <li class="flex items-center">
                      <svg class="w-4 h-4 text-green-500 mr-2" fill="currentColor" viewBox="0 0 20 20">
                        <path fill-rule="evenodd" d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z" clip-rule="evenodd" />
                      </svg>
                      <span class="text-gray-700 capitalize"><%= String.replace(capability, "_", " ") %></span>
                    </li>
                  <% end %>
                </ul>
              <% else %>
                <p class="text-gray-500">Loading capabilities...</p>
              <% end %>
            </div>
          </div>
          
          <div class="bg-white rounded-lg shadow">
            <div class="px-6 py-4 border-b border-gray-200">
              <h3 class="text-lg font-medium text-gray-900">Performance Metrics</h3>
            </div>
            <div class="p-6">
              <div class="space-y-4">
                <div class="flex justify-between">
                  <span class="text-gray-600">Max Batch Size</span>
                  <span class="font-medium"><%= get_in(@worker_metrics, ["performance", "max_batch_size"]) || "N/A" %></span>
                </div>
                <div class="flex justify-between">
                  <span class="text-gray-600">Average Processing Time</span>
                  <span class="font-medium"><%= get_in(@worker_metrics, ["performance", "avg_processing_time_ms"]) || "N/A" %>ms</span>
                </div>
                <div class="flex justify-between">
                  <span class="text-gray-600">Worker ID</span>
                  <span class="font-medium font-mono text-sm"><%= @worker_metrics["worker_id"] || "N/A" %></span>
                </div>
              </div>
            </div>
          </div>
        </div>

        <!-- Processing Stats -->
        <div class="mt-8 bg-white rounded-lg shadow">
          <div class="px-6 py-4 border-b border-gray-200">
            <h3 class="text-lg font-medium text-gray-900">Processing Statistics</h3>
          </div>
          <div class="p-6">
            <div class="grid grid-cols-1 md:grid-cols-3 gap-4">
              <div class="text-center">
                <p class="text-3xl font-bold text-blue-600"><%= @processing_stats.total_processed %></p>
                <p class="text-gray-600">Total Processed</p>
              </div>
              <div class="text-center">
                <p class="text-3xl font-bold text-green-600"><%= if @processing_stats.current_throughput == 0, do: "0.00", else: Float.round(@processing_stats.current_throughput, 2) %></p>
                <p class="text-gray-600">Images/Second</p>
              </div>
              <div class="text-center">
                <p class="text-3xl font-bold text-purple-600"><%= @processing_stats.avg_processing_time %></p>
                <p class="text-gray-600">Avg Time (ms)</p>
              </div>
            </div>
          </div>
        </div>

        <!-- Upload Interface -->
        <div class="mt-8 bg-white rounded-lg shadow">
          <div class="px-6 py-4 border-b border-gray-200">
            <h3 class="text-lg font-medium text-gray-900">Test Image Processing</h3>
          </div>
          <div class="p-6">
            <div class="border-2 border-dashed border-gray-300 rounded-lg p-8 text-center">
              <svg class="mx-auto h-12 w-12 text-gray-400" stroke="currentColor" fill="none" viewBox="0 0 48 48">
                <path d="M28 8H12a4 4 0 00-4 4v20m32-12v8m0 0v8a4 4 0 01-4 4H12a4 4 0 01-4-4v-4m32-4l-3.172-3.172a4 4 0 00-5.656 0L28 28M8 32l9.172-9.172a4 4 0 015.656 0L28 28m0 0l4 4m4-24h8m-4-4v8m-12 4h.02" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" />
              </svg>
              <p class="mt-2 text-gray-600">Upload images to test processing performance</p>
              <p class="text-sm text-gray-500">Use the API endpoints: POST /api/process/single or /api/process/batch</p>
            </div>
          </div>
        </div>
      </div>
    </div>
    """
  end

  defp update_worker_status(socket) do
    case PythonWorker.health_check() do
      {:ok, _health_data} ->
        assign(socket, :worker_status, "healthy")
        
      {:error, _reason} ->
        assign(socket, :worker_status, "unavailable")
    end
  end

  defp update_worker_metrics(socket) do
    case PythonWorker.get_metrics() do
      {:ok, metrics} ->
        assign(socket, :worker_metrics, metrics)
        
      {:error, _reason} ->
        assign(socket, :worker_metrics, %{})
    end
  end
end