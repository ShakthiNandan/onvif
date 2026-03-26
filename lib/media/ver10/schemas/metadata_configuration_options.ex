defmodule Onvif.Media.Ver10.Schemas.MetadataConfigurationOptions do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :ptz_status_supported, :boolean
    field :analytics_supported, :boolean
    field :events_supported, :boolean
  end

  def parse(xml_node) do
    %{
      ptz_status_supported: xml_node |> xpath(~x"./tt:PTZStatusSupported/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
      analytics_supported: xml_node |> xpath(~x"./tt:AnalyticsSupported/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true",
      events_supported: xml_node |> xpath(~x"./tt:EventsSupported/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")) == "true"
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:ptz_status_supported, :analytics_supported, :events_supported])
  end
end
