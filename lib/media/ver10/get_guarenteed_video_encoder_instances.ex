defmodule Onvif.Media.Ver10.GetGuaranteedNumberOfVideoEncoderInstances do
  import SweetXml
  import XmlBuilder

  require Logger

  alias Onvif.Device

  def soap_action,
    do: "http://www.onvif.org/ver10/media/wsdl/GetGuaranteedNumberOfVideoEncoderInstances"

  @spec request(Device.t(), list) :: {:ok, any} | {:error, map()}
  def request(device, args), do: Onvif.Media.Ver10.Media.request(device, args, __MODULE__)

  def request_body(configuration_token) do
    element(:"s:Body", [
      element(:"trt:GetGuaranteedNumberOfVideoEncoderInstances", [
        element(:"trt:ConfigurationToken", configuration_token)
      ])
    ])
  end

  def response(xml_response_body) do
    doc = parse(xml_response_body, namespace_conformant: true, quiet: true)

    total = xpath(doc,
      ~x"//s:Envelope/s:Body/trt:GetGuaranteedNumberOfVideoEncoderInstancesResponse/trt:TotalNumber/text()"i
      |> add_namespace("s", "http://www.w3.org/2003/05/soap-envelope")
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl"))

    jpeg = xpath(doc,
      ~x"//trt:GetGuaranteedNumberOfVideoEncoderInstancesResponse/trt:JPEG/text()"io
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl"))

    h264 = xpath(doc,
      ~x"//trt:GetGuaranteedNumberOfVideoEncoderInstancesResponse/trt:H264/text()"io
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl"))

    mpeg4 = xpath(doc,
      ~x"//trt:GetGuaranteedNumberOfVideoEncoderInstancesResponse/trt:MPEG4/text()"io
      |> add_namespace("trt", "http://www.onvif.org/ver10/media/wsdl"))

    {:ok, %{total: total, jpeg: jpeg, h264: h264, mpeg4: mpeg4}}
  end
end
