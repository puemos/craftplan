defmodule CraftplanWeb.LiveSettings do
  @moduledoc """
  Loads instance settings and sets the language on both static and connected mounts.
  """

  import Phoenix.Component

  alias Craftplan.Settings

  def on_mount(:default, _params, session, socket) do
    socket =
      socket
      |> assign_new(:settings, &load_settings/0)
      |> assign(:time_zone, session["timezone"])

    CraftplanWeb.Gettext.put_locale(socket.assigns.settings.locale)
    {:cont, socket}
  end

  def on_mount(:locale_only, _params, _session, socket) do
    put_public_locale()
    {:cont, socket}
  end

  # Public pages may be viewed before setup. Never create or expose the settings record here.
  def put_public_locale do
    case Settings.get_settings(query: [select: [:locale]]) do
      {:ok, %{locale: locale}} -> CraftplanWeb.Gettext.put_locale(locale)
      _ -> CraftplanWeb.Gettext.put_locale(nil)
    end
  end

  defp load_settings do
    case Settings.get_settings() do
      {:ok, settings} -> settings
      {:error, _error} -> Settings.init!()
    end
  end
end
