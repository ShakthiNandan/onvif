defmodule Onvif.Media.Ver10.Schemas.AudioSourceConfigurationOptions do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    embeds_many :options, Option, primary_key: false do
      field :encoding, :string
      field :bitrate_list, {:array, :integer}
      field :sample_rate_list, {:array, :integer}
    end
  end

  def parse(xml_node) do
    options =
      xml_node
      |> xpath(
        ~x"./tt:Options"l
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema")
      )
      |> Enum.map(fn opt ->
        %{
          encoding: opt |> xpath(~x"./tt:Encoding/text()"s
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          bitrate_list: opt |> xpath(~x"./tt:BitrateList/tt:Items/text()"li
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
          sample_rate_list: opt |> xpath(~x"./tt:SampleRateList/tt:Items/text()"li
            |> add_namespace("tt", "http://www.onvif.org/ver10/schema")),
        }
      end)

    %{options: options}
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [])
    |> cast_embed(:options, with: &option_changeset/2)
  end

  defp option_changeset(schema, attrs) do
    schema
    |> cast(attrs, [:encoding, :bitrate_list, :sample_rate_list])
    |> validate_required([:encoding])
  end
end
