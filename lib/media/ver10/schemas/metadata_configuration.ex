defmodule Onvif.Media.Ver10.Schemas.MetadataConfiguration do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :name, :string
    field :use_count, :integer
    field :session_timeout, :string
    field :analytics, :boolean
    field :ptz_status_position, :boolean
    field :ptz_status_move_status, :boolean
    field :events, :boolean
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      name: xml_node |> xpath(~x"./tt:Name/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      use_count: xml_node |> xpath(~x"./tt:UseCount/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      session_timeout: xml_node |> xpath(~x"./tt:SessionTimeout/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      analytics: xml_node |> xpath(~x"./tt:Analytics/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
      ptz_status_position: xml_node |> xpath(~x"./tt:PTZStatus/tt:Position/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
      ptz_status_move_status: xml_node |> xpath(~x"./tt:PTZStatus/tt:MoveStatus/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
      events: xml_node |> xpath(~x"./tt:Events/tt:PullMessages/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true"
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :name, :use_count, :session_timeout,
                    :analytics, :ptz_status_position, :ptz_status_move_status, :events])
    |> validate_required([:token])
  end
end
