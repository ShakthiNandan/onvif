defmodule Onvif.Media.Ver10.GetVideoSourceModes do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.VideoSourceMode

  def soap_action, do: "http://www.onvif.org/ver10/media/wsdl/GetVideoSourceModes"

  @spec request(Device.t(), list) :: {:ok, any} | {:error, map()}
  def request(device, args), do: Onvif.Media.Ver10.Media.request(device, args, __MODULE__)

  def request_body(video_source_token) do
    element(:"s:Body", [
      element(:"trt:GetVideoSourceModes", [
        element(:"trt:VideoSourceToken", video_source_token)
      ])
    ])
  end

  def response(xml_response_body) do
    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetVideoSourceModesResponse/trt:VideoSourceModes"el
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> Enum.reduce([], fn node, acc ->
      case VideoSourceMode.parse(node) do
        {:ok, mode} -> [mode | acc]
        {:error, cs} ->
          Logger.error("Discarding invalid VideoSourceMode: #{inspect(cs)}")
          acc
      end
    end)
    |> Enum.reverse()
    |> then(&{:ok, &1})
  end
end
