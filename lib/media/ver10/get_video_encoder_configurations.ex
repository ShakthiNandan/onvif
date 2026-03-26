defmodule Onvif.Media.Ver10.GetVideoEncoderConfigurations do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device

  def soap_action,
    do: "http://www.onvif.org/ver10/media/wsdl/GetVideoEncoderConfigurations"

  @spec request(Device.t()) :: {:ok, any} | {:error, map()}
  def request(device), do: Onvif.Media.Ver10.Media.request(device, __MODULE__)

  def request_body do
    element(:"s:Body", [element(:"trt:GetVideoEncoderConfigurations")])
  end

  def response(xml_response_body) do
    alias Onvif.Media.Ver10.Schemas.Profile.VideoEncoderConfiguration

    xml_response_body
    |> parse(namespace_conformant: true, quiet: true)
    |> xpath(
      ~x"//s:Envelope/s:Body/trt:GetVideoEncoderConfigurationsResponse/trt:Configurations"el
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl")
    )
    |> Enum.reduce([], fn node, acc ->
      parsed = VideoEncoderConfiguration.parse(node)

      case normalize_video_encoder_config(parsed) do
        {:ok, config} ->
          [config | acc]

        {:error, reason} ->
          Logger.error("Discarding invalid VideoEncoderConfiguration: #{inspect(reason)}")
          acc
      end
    end)
    |> Enum.reverse()
    |> then(&{:ok, &1})
  end

  defp normalize_video_encoder_config(nil), do: {:error, :empty}
  defp normalize_video_encoder_config({:ok, _} = ok), do: ok
  defp normalize_video_encoder_config({:error, _} = error), do: error

  defp normalize_video_encoder_config(%{} = parsed) do
    Onvif.Media.Ver10.Schemas.Profile.VideoEncoderConfiguration.to_struct(parsed)
  end

  defp normalize_video_encoder_config(other), do: {:error, {:unexpected_parse_result, other}}
end
