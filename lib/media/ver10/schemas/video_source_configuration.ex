defmodule Onvif.Media.Ver10.Schemas.VideoSourceConfiguration do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :name, :string
    field :use_count, :integer
    field :source_token, :string
    field :bounds_x, :integer
    field :bounds_y, :integer
    field :bounds_width, :integer
    field :bounds_height, :integer
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      name: xml_node |> xpath(~x"./tt:Name/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      use_count: xml_node |> xpath(~x"./tt:UseCount/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      source_token: xml_node |> xpath(~x"./tt:SourceToken/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      bounds_x: xml_node |> xpath(~x"./tt:Bounds/@x"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      bounds_y: xml_node |> xpath(~x"./tt:Bounds/@y"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      bounds_width: xml_node |> xpath(~x"./tt:Bounds/@width"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      bounds_height: xml_node |> xpath(~x"./tt:Bounds/@height"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :name, :use_count, :source_token,
                    :bounds_x, :bounds_y, :bounds_width, :bounds_height])
    |> validate_required([:token])
  end
end