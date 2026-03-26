defmodule Onvif.Media.Ver10.GetMetadataConfiguration do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.MetadataConfiguration

  def soap_action, do: "http://www.onvif.org/ver10/media/wsdl/GetMetadataConfiguration"

  @spec request(Device.t(), list) :: {:ok, any} | {:error, map()}
  def request(device, args), do: Onvif.Media.Ver10.Media.request(device, args, __MODULE__)

  def request_body(configuration_token) do
    element(:"s:Body", [
      element(:"trt:GetMetadataConfiguration", [
        element(:"trt:ConfigurationToken", configuration_token)
      ])
    ])
  end

  def response(xml_response_body) do
    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetMetadataConfigurationResponse/trt:Configuration"e
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> case do
      nil ->
        {:ok, nil}

      node ->
        case MetadataConfiguration.parse(node) do
          {:ok, config} -> {:ok, config}
          {:error, cs} ->
            Logger.error("Discarding invalid MetadataConfiguration: #{inspect(cs)}")
            {:ok, nil}
        end
    end
  end
end
