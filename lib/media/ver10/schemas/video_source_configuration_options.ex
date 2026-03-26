defmodule Onvif.Media.Ver10.Schemas.VideoSourceConfigurationOptions do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :max_limit, :integer

    embeds_many :video_source_tokens_available, VideoSourceToken, primary_key: false do
      field :token, :string
    end

    embeds_one :bounds_range, BoundsRange, primary_key: false do
      embeds_one :x_range, XRange, primary_key: false do
        field :min, :integer
        field :max, :integer
      end

      embeds_one :y_range, YRange, primary_key: false do
        field :min, :integer
        field :max, :integer
      end

      embeds_one :width_range, WidthRange, primary_key: false do
        field :min, :integer
        field :max, :integer
      end

      embeds_one :height_range, HeightRange, primary_key: false do
        field :min, :integer
        field :max, :integer
      end
    end
  end

  def parse(xml_node) do

    %{
      max_limit: xml_node |> xpath(~x"./tt:MaxLimit/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
      video_source_tokens_available:
        xml_node
        |> xpath(~x"./tt:VideoSourceTokensAvailable/text()"ls
          |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        |> Enum.map(&%{token: &1}),
      bounds_range: %{
        x_range: %{
          min: xml_node |> xpath(~x"./tt:BoundsRange/tt:XRange/tt:Min/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          max: xml_node |> xpath(~x"./tt:BoundsRange/tt:XRange/tt:Max/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        },
        y_range: %{
          min: xml_node |> xpath(~x"./tt:BoundsRange/tt:YRange/tt:Min/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          max: xml_node |> xpath(~x"./tt:BoundsRange/tt:YRange/tt:Max/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        },
        width_range: %{
          min: xml_node |> xpath(~x"./tt:BoundsRange/tt:WidthRange/tt:Min/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          max: xml_node |> xpath(~x"./tt:BoundsRange/tt:WidthRange/tt:Max/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        },
        height_range: %{
          min: xml_node |> xpath(~x"./tt:BoundsRange/tt:HeightRange/tt:Min/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          max: xml_node |> xpath(~x"./tt:BoundsRange/tt:HeightRange/tt:Max/text()"i |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
        }
      }
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:max_limit])
    |> cast_embed(:video_source_tokens_available, with: &token_changeset/2)
    |> cast_embed(:bounds_range, with: &bounds_range_changeset/2)
  end

  defp token_changeset(schema, attrs) do
    cast(schema, attrs, [:token])
  end

  defp bounds_range_changeset(schema, attrs) do
    schema
    |> cast(attrs, [])
    |> cast_embed(:x_range, with: &range_changeset/2)
    |> cast_embed(:y_range, with: &range_changeset/2)
    |> cast_embed(:width_range, with: &range_changeset/2)
    |> cast_embed(:height_range, with: &range_changeset/2)
  end

  defp range_changeset(schema, attrs) do
    cast(schema, attrs, [:min, :max])
  end
end
