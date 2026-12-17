defmodule NerveCenter.Runtime.DeviceSupervisor do
  @moduledoc false

  use Supervisor

  @devices NerveCenter.Topology.enabled_devices()

  def start_link(_opts) do
    Supervisor.start_link(__MODULE__, %{}, name: __MODULE__)
  end

  @impl true
  def init(_arg) do
    # config/test.exs sets this to false so `mix test` never polls real devices.
    children =
      if Application.get_env(:nerve_center, :start_device_trees, true) do
        Enum.map(@devices, &device_tree_child/1)
      else
        []
      end

    Supervisor.init(children, strategy: :one_for_one)
  end

  defp device_tree_child(device) do
    Supervisor.child_spec({NerveCenter.Runtime.DeviceTree, device: device},
      id: {:device_tree, device.id}
    )
  end
end
