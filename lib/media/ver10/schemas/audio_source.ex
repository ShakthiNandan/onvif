defmodule Onvif.Media.Ver10.Schemas.AudioSource do
  use Ecto.Schema
  import Ecto.Changeset
  import SweetXml

  @primary_key false
  embedded_schema do
    field :token, :string
    field :channels, :integer
  end

  def parse(xml_node) do
    %{
      token: xml_node |> xpath(~x"./@token"s),
      channels: xml_node |> xpath(~x"./tt:Channels/text()"i
        |> add_namespace("tt", "http://www.onvif.org/ver10/schema"))
    }
    |> changeset()
    |> apply_action(:validate)
  end

  def changeset(attrs) do
    %__MODULE__{}
    |> cast(attrs, [:token, :channels])
    |> validate_required([:token])
  end
end