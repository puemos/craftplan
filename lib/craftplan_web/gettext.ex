defmodule CraftplanWeb.Gettext do
  @moduledoc """
  A module providing Internationalization with a gettext-based API.

  By using [Gettext](https://hexdocs.pm/gettext), your module compiles translations
  that you can use in your application. To use this Gettext backend module,
  call `use Gettext` and pass it as an option:

      use Gettext, backend: CraftplanWeb.Gettext

      # Simple translation
      gettext("Here is the string to translate")

      # Plural translation
      ngettext("Here is the string to translate",
               "Here are the strings to translate",
               3)

      # Domain-based translation
      dgettext("errors", "Here is the error message to translate")

  See the [Gettext Docs](https://hexdocs.pm/gettext) for detailed usage.
  """
  use Gettext.Backend, otp_app: :craftplan

  @language_names %{"en" => "English", "sv" => "Svenska"}

  def locales, do: Gettext.known_locales(__MODULE__)

  def html_lang, do: __MODULE__ |> Gettext.get_locale() |> String.replace("_", "-")

  def language_name(locale), do: Map.get(@language_names, locale, locale)

  def language_options do
    Enum.map(locales(), fn locale -> {language_name(locale), locale} end)
  end

  def resolve_locale(saved, configured \\ Application.get_env(:craftplan, :default_locale)) do
    supported = locales()
    Enum.find([saved, configured], "en", &(&1 in supported))
  end

  def put_locale(saved) do
    Gettext.put_locale(__MODULE__, resolve_locale(saved))
  end
end
