defmodule Onvif.Media.Ver10.GetMetadataConfigurationOptions do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.MetadataConfigurationOptions

  def soap_action,
    do: "http://www.onvif.org/ver10/media/wsdl/GetMetadataConfigurationOptions"

  @spec request(Device.t(), list) :: {:ok, any} | {:error, map()}
  def request(device, args), do: Onvif.Media.Ver10.Media.request(device, args, __MODULE__)

  def request_body(configuration_token \\ nil, profile_token \\ nil) do
    inner =
      [
        if(configuration_token, do: element(:"trt:ConfigurationToken", configuration_token)),
        if(profile_token, do: element(:"trt:ProfileToken", profile_token))
      ]
      |> Enum.reject(&is_nil/1)

    element(:"s:Body", [element(:"trt:GetMetadataConfigurationOptions", inner)])
  end

  def response(xml_response_body) do
    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetMetadataConfigurationOptionsResponse/trt:Options"e
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> case do
      nil ->
        {:ok, nil}

      node ->
        case MetadataConfigurationOptions.parse(node) do
          {:ok, options} -> {:ok, options}
          {:error, cs} ->
            Logger.error("Discarding invalid MetadataConfigurationOptions: #{inspect(cs)}")
            {:ok, nil}
        end
    end
  end
end
