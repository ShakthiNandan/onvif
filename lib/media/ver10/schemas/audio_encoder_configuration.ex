defmodule Onvif.Media.Ver10.Schemas.AudioEncoderConfiguration do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  defmodule MulticastConfiguration do
    use Ecto.Schema
    import Ecto.Changeset

    defmodule IPAddress do
      use Ecto.Schema
      import Ecto.Changeset

      @primary_key false
      embedded_schema do
        field :type, Ecto.Enum, values: [ipv4: "IPv4", ipv6: "IPv6"]
        field :ipv4_address, :string
        field :ipv6_address, :string
      end

      def changeset(struct \\ %__MODULE__{}, attrs) do
        struct
        |> cast(attrs, [:type, :ipv4_address, :ipv6_address])
        |> validate_required([:type])
      end
    end

    @primary_key false
    embedded_schema do
      embeds_one :ip_address, IPAddress
      field :port, :integer
      field :ttl, :integer
      field :auto_start, :boolean
    end

    def changeset(struct \\ %__MODULE__{}, attrs) do
      struct
      |> cast(attrs, [:port, :ttl, :auto_start])
      |> cast_embed(:ip_address, with: &IPAddress.changeset/2)
    end
  end

  @primary_key false
  embedded_schema do
    field :token, :string
    field :name, :string
    field :use_count, :integer
    field :encoding, Ecto.Enum, values: [G711: "G711", G726: "G726", AAC: "AAC"]
    field :bitrate, :integer
    field :sample_rate, :integer
    field :session_timeout, :string
    embeds_one :multicast_configuration, MulticastConfiguration
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      name: xml_node |> xpath(
        ~x"./tt:Name/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      use_count: xml_node |> xpath(
        ~x"./tt:UseCount/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      encoding: xml_node |> xpath(
        ~x"./tt:Encoding/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      bitrate: xml_node |> xpath(
        ~x"./tt:Bitrate/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      sample_rate: xml_node |> xpath(
        ~x"./tt:SampleRate/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      session_timeout: xml_node |> xpath(
        ~x"./tt:SessionTimeout/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      multicast_configuration: %{
        port: xml_node |> xpath(
          ~x"./tt:Multicast/tt:Port/text()"i
          |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
        ttl: xml_node |> xpath(
          ~x"./tt:Multicast/tt:TTL/text()"i
          |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
        auto_start: xml_node |> xpath(
          ~x"./tt:Multicast/tt:AutoStart/text()"s
          |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
        ip_address: %{
          type: xml_node |> xpath(
            ~x"./tt:Multicast/tt:Address/tt:Type/text()"s
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          ipv4_address: xml_node |> xpath(
            ~x"./tt:Multicast/tt:Address/tt:IPv4Address/text()"s
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          ipv6_address: xml_node |> xpath(
            ~x"./tt:Multicast/tt:Address/tt:IPv6Address/text()"s
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        }
      }
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :name, :use_count, :encoding, :bitrate, :sample_rate, :session_timeout])
    |> cast_embed(:multicast_configuration, with: &MulticastConfiguration.changeset/2)
    |> validate_required([:token])
  end
end
