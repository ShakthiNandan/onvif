defmodule Onvif.Media.Ver10.Schemas.VideoAnalyticsConfiguration do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :name, :string
    field :use_count, :integer
    field :rules, {:array, :map}
  end

  def parse(xml_node) do
    rules =
      xml_node
      |> xpath(
        ~x"./tt:AnalyticsEngineConfiguration/tt:AnalyticsModule"l
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")
      )
      |> Enum.map(fn rule ->
        %{
          name: rule |> xpath(~x"./@Name"s),
          type: rule |> xpath(~x"./@Type"s),
          parameters:
            rule
            |> xpath(~x"./tt:Parameters/tt:SimpleItem"l
              |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
            |> Enum.map(fn p ->
              %{
                name:  p |> xpath(~x"./@Name"s),
                value: p |> xpath(~x"./@Value"s)
              }
            end)
        }
      end)

    %{
      token:     xml_node |> xpath(~x"./@token"s),
      name:      xml_node |> xpath(~x"./tt:Name/text()"s
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      use_count: xml_node |> xpath(~x"./tt:UseCount/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      rules:     rules
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :name, :use_count, :rules])
    |> validate_required([:token])
  end
end
