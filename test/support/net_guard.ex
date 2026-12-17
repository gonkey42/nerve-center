defmodule NerveCenter.TestSupport.NetGuard do
  @moduledoc """
  Req plugin for the test environment: refuses every request whose host is
  not loopback, so `mix test` can never reach a real device.

  Set as Req's default plugin in config/test.exs.
  """

  @loopback ["127.0.0.1", "localhost", "::1"]

  def attach(%Req.Request{} = request) do
    Req.Request.append_request_steps(request, nerve_center_net_guard: &guard/1)
  end

  def loopback?(host), do: host in @loopback

  defp guard(%Req.Request{url: %URI{host: host}} = request) do
    if loopback?(host) do
      request
    else
      Req.Request.halt(
        request,
        RuntimeError.exception("test net guard refused a request to #{inspect(host)}")
      )
    end
  end
end
