defmodule Onvif.Media.Ver10.Schemas.VideoSourceMode do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :enabled, :boolean
    field :max_framerate, :float
    field :max_resolution_width, :integer
    field :max_resolution_height, :integer
    field :encodings, {:array, :string}
    field :reboot_needed, :boolean
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      enabled: xml_node |> xpath(~x"./@Enabled"s) == "true",
      max_framerate: xml_node |> xpath(~x"./tt:MaxFramerate/text()"f
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      max_resolution_width: xml_node |> xpath(~x"./tt:MaxResolution/tt:Width/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      max_resolution_height: xml_node |> xpath(~x"./tt:MaxResolution/tt:Height/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      encodings: xml_node |> xpath(~x"./tt:Encodings/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        |> String.split(" ", trim: true),
      reboot_needed: xml_node |> xpath(~x"./tt:RebootNeeded/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true"
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :enabled, :max_framerate, :max_resolution_width,
                    :max_resolution_height, :encodings, :reboot_needed])
    |> validate_required([:token])
  end
end
