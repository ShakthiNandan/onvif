defmodule Onvif.Media.Ver10.Schemas.VideoSource do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :framerate, :float
    field :resolution_width, :integer
    field :resolution_height, :integer
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      framerate: xml_node |> xpath(~x"./tt:Framerate/text()"f
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      resolution_width: xml_node |> xpath(~x"./tt:Resolution/tt:Width/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      resolution_height: xml_node |> xpath(~x"./tt:Resolution/tt:Height/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :framerate, :resolution_width, :resolution_height])
    |> validate_required([:token])
  end
end