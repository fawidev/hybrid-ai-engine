defmodule HybridAiEngineWeb.CoreComponents do
  @moduledoc """
  Provides core UI components.
  """
  use Phoenix.Component

  attr :flash, :map, required: true, doc: "the map of flash messages"

  def flash_group(assigns) do
    ~H"""
    <div class="flash-group">
      <div
        :for={{type, msg} <- @flash}
        id={"flash-#{type}"}
        class={[
          "flash rounded-lg p-4 mb-4 text-sm",
          type == :info && "bg-blue-50 text-blue-700",
          type == :error && "bg-red-50 text-red-700"
        ]}
        role="alert"
      >
        <%= msg %>
      </div>
    </div>
    """
  end

end