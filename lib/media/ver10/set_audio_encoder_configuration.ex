defmodule Onvif.Media.Ver10.SetAudioEncoderConfiguration do
  import SweetXml
  import XmlBuilder

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.AudioEncoderConfiguration

  def soap_action, do: "http://www.onvif.org/ver10/media/wsdl/SetAudioEncoderConfiguration"

  @spec request(Device.t(), list) :: {:ok, any} | {:error, map()}
  def request(device, args),
    do: Onvif.Media.Ver10.Media.request(device, args, __MODULE__)

  @spec request_body(%AudioEncoderConfiguration{}) :: tuple()
  def request_body(%AudioEncoderConfiguration{} = config) do
    element(:"s:Body", [
      element(:"trt:SetAudioEncoderConfiguration", [
        element(:"trt:Configuration", %{"token" => config.token}, [
          element(:"tt:Name", config.name),
          element(:"tt:UseCount", config.use_count),
          element(
            :"tt:Encoding",
            Keyword.fetch!(
              Ecto.Enum.mappings(config.__struct__, :encoding),
              config.encoding
            )
          ),
          element(:"tt:Bitrate", config.bitrate),
          element(:"tt:SampleRate", config.sample_rate),
          multicast_element(config.multicast_configuration),
          element(:"tt:SessionTimeout", config.session_timeout)
        ]),
        element(:"trt:ForcePersistence", true)
      ])
    ])
  end

  defp multicast_element(%{ip_address: %{type: :ipv4}} = multicast) do
    element(:"tt:Multicast", [
      element(:"tt:Address", [
        element(
          :"tt:Type",
          Keyword.fetch!(
            Ecto.Enum.mappings(multicast.ip_address.__struct__, :type),
            multicast.ip_address.type
          )
        ),
        element(:"tt:IPv4Address", multicast.ip_address.ipv4_address)
      ]),
      element(:"tt:Port", multicast.port),
      element(:"tt:TTL", multicast.ttl),
      element(:"tt:AutoStart", multicast.auto_start)
    ])
  end

  defp multicast_element(%{ip_address: %{type: :ipv6}} = multicast) do
    element(:"tt:Multicast", [
      element(:"tt:Address", [
        element(
          :"tt:Type",
          Keyword.fetch!(
            Ecto.Enum.mappings(multicast.ip_address.__struct__, :type),
            multicast.ip_address.type
          )
        ),
        element(:"tt:IPv6Address", multicast.ip_address.ipv6_address)
      ]),
      element(:"tt:Port", multicast.port),
      element(:"tt:TTL", multicast.ttl),
      element(:"tt:AutoStart", multicast.auto_start)
    ])
  end

  @spec response(String.t()) :: {:ok, String.t()}
  def response(xml_response_body) do
    res =
      xml_response_body
      |> parse(namespace_conformant: true, quiet: true)
      |> xpath(
        ~x"//s:Envelope/s:Body/trt:SetAudioEncoderConfigurationResponse/text()"s
        |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
        |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")
      )

    {:ok, res}
  end
end
