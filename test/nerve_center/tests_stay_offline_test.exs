defmodule NerveCenter.TestsStayOfflineTest do
  use ExUnit.Case, async: true

  alias NerveCenter.Sources.Support
  alias NerveCenter.TestSupport.NetGuard
  alias NerveCenter.Topology

  @url_keys [
    :frigate_base_url,
    :glances_base_url,
    :home_assistant_base_url,
    :immich_base_url,
    :pihole_base_url,
    :plex_base_url,
    :supervisor_bridge_base_url,
    :unifi_base_url
  ]

  test "no device pollers run in the test environment" do
    assert Supervisor.which_children(NerveCenter.Runtime.DeviceSupervisor) == []
  end

  test "Req refuses any host other than loopback" do
    # 192.0.2.1 is a documentation address (TEST-NET-1); the guard stops the
    # request before any connection is tried.
    assert {:error, {:request, message}} = Support.request_json("http://192.0.2.1/api/config")
    assert message =~ "test net guard refused"

    assert {:error, {:request, message}} = Support.request_binary("http://100.64.0.1:8123/")
    assert message =~ "test net guard refused"
  end

  test "every device endpoint in the test topology is loopback" do
    for device <- Topology.all_devices(), key <- @url_keys, url = Map.get(device, key) do
      assert NetGuard.loopback?(URI.parse(url).host),
             "#{device.id} #{key} points off this Mac: #{url}"
    end

    for device <- Topology.all_devices(), host = Map.get(device, :nut_host) do
      assert NetGuard.loopback?(host), "#{device.id} nut_host points off this Mac: #{host}"
    end
  end
end
