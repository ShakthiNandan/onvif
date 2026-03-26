defmodule Onvif.Media.Ver10.GetVideoAnalyticsConfigurations do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.VideoAnalyticsConfiguration

  def soap_action,
    do: "http://www.onvif.org/ver10/media/wsdl/GetVideoAnalyticsConfigurations"

  @spec request(Device.t()) :: {:ok, any} | {:error, map()}
  def request(device), do: Onvif.Media.Ver10.Media.request(device, __MODULE__)

  def request_body do
    element(:"s:Body", [element(:"trt:GetVideoAnalyticsConfigurations")])
  end

  def response(xml_response_body) do
    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetVideoAnalyticsConfigurationsResponse/trt:Configurations"el
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> Enum.reduce([], fn node, acc ->
      case VideoAnalyticsConfiguration.parse(node) do
        {:ok, config} -> [config | acc]
        {:error, cs} ->
          Logger.error("Discarding invalid VideoAnalyticsConfiguration: #{inspect(cs)}")
          acc
      end
    end)
    |> Enum.reverse()
    |> then(&{:ok, &1})
  end
end
