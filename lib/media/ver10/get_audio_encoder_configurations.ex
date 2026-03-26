defmodule Onvif.Media.Ver10.GetAudioEncoderConfigurations do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device
  alias Onvif.Media.Ver10.Schemas.AudioEncoderConfiguration

  def soap_action, do: "http://www.onvif.org/ver10/media/wsdl/GetAudioEncoderConfigurations"

  @spec request(Device.t()) :: {:ok, any} | {:error, map()}
  def request(device), do: Onvif.Media.Ver10.Media.request(device, __MODULE__)

  def request_body do
    element(:"s:Body", [element(:"trt:GetAudioEncoderConfigurations")])
  end

  def response(xml_response_body) do
    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetAudioEncoderConfigurationsResponse/trt:Configurations"el
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> Enum.reduce([], fn node, acc ->
      case AudioEncoderConfiguration.parse(node) do
        {:ok, config} ->
          [config | acc]

        {:error, changeset} ->
          Logger.error("Discarding invalid AudioEncoderConfiguration: #{inspect(changeset)}")
          acc
      end
    end)
    |> Enum.reverse()
    |> then(&{:ok, &1})
  end
end
