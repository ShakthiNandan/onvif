defmodule Onvif.Media.Ver10.Schemas.AudioSourceConfigurationOptions do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :input_tokens_available, {:array, :string}
  end

  def parse(xml_node) do
    %{
      input_tokens_available:
        xml_node
        |> xpath(~x"./tt:InputTokensAvailable/text()"ls
          |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:input_tokens_available])
  end
end
