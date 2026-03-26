defmodule Onvif.Media.Ver10.SetAudioEncoderConfigurationTest do
  alias Onvif.Media.Ver10.Schemas.AudioEncoderConfiguration
  use ExUnit.Case, async: true

  @moduletag capture_log: true

  describe "SetAudioEncoderConfiguration/2" do
    test "should update the audio encoder configuration" do
      xml_response = File.read!("test/media/ver10/fixtures/set_audio_encoder_configuration_response_success.xml")

      device = Onvif.Factory.device()

      Mimic.expect(Tesla, :request, fn _client, _opts ->
        {:ok, %{status: 200, body: xml_response}}
      end)

      {:ok, config} = AudioEncoderConfiguration.to_struct(%{
        token: "AudioToken_1",
        name: "AudioConfig",
        use_count: 1,
        encoding: :G711,
        bitrate: 64,
        sample_rate: 8,
        session_timeout: "PT30S",
        multicast_configuration: %{
          port: 1234,
          ttl: 1,
          auto_start: true,
          ip_address: %{
            type: :ipv4,
            ipv4_address: "239.1.1.1"
          }
        }
      })

      {:ok, res} = Onvif.Media.Ver10.SetAudioEncoderConfiguration.request(device, [config])

      assert res == ""
    end

    test "should update the audio encoder configuration with IPv6" do
      xml_response = File.read!("test/media/ver10/fixtures/set_audio_encoder_configuration_response_success.xml")

      device = Onvif.Factory.device()

      Mimic.expect(Tesla, :request, fn _client, _opts ->
        {:ok, %{status: 200, body: xml_response}}
      end)

      {:ok, config} = AudioEncoderConfiguration.to_struct(%{
        token: "AudioToken_1",
        name: "AudioConfig",
        use_count: 1,
        encoding: :G711,
        bitrate: 64,
        sample_rate: 8,
        session_timeout: "PT30S",
        multicast_configuration: %{
          port: 1234,
          ttl: 1,
          auto_start: true,
          ip_address: %{
            type: :ipv6,
            ipv6_address: "FF02::1"
          }
        }
      })

      {:ok, res} = Onvif.Media.Ver10.SetAudioEncoderConfiguration.request(device, [config])

      assert res == ""
    end
  end
end
