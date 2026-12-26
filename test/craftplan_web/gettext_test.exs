defmodule CraftplanWeb.GettextTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias CraftplanWeb.Components.Utils
  alias CraftplanWeb.Gettext, as: Translations
  alias CraftplanWeb.Layouts
  alias CraftplanWeb.LiveSettings
  alias CraftplanWeb.Navigation
  alias Phoenix.LiveView.Socket

  @endpoint CraftplanWeb.Endpoint

  test "the language picker includes all compiled catalogs and uses native names" do
    options = Translations.language_options()
    assert {"English", "en"} in options
    assert {"Svenska", "sv"} in options

    assert Enum.sort(Enum.map(options, &elem(&1, 1))) ==
             Enum.sort(Gettext.known_locales(Translations))
  end

  test "saved settings override the deployment default and unknown locales fall back safely" do
    assert Translations.resolve_locale("en", "sv") == "en"
    assert Translations.resolve_locale("sv", "en") == "sv"
    assert Translations.resolve_locale(nil, "sv") == "sv"
    assert Translations.resolve_locale("removed", "sv") == "sv"
    assert Translations.resolve_locale(nil, "unknown") == "en"
    assert Translations.resolve_locale(nil, nil) == "en"
  end

  test "settings accept installed languages and clearing the override, but reject unknown codes" do
    settings = %Craftplan.Settings.Settings{locale: "sv"}

    for locale <- ["en", "sv", ""] do
      changeset = Ash.Changeset.for_update(settings, :update, %{locale: locale})
      assert changeset.valid?
    end

    invalid = Ash.Changeset.for_update(settings, :update, %{locale: "unknown"})
    refute invalid.valid?
    assert Enum.any?(invalid.errors, &match?(%{field: :locale}, &1))
  end

  test "mounting a view applies the saved language before building navigation" do
    for {locale, label} <- [{"sv", "Inställningar"}, {"en", "Settings"}] do
      socket = %Socket{assigns: %{__changed__: %{}, settings: %{locale: locale}}}

      assert {:cont, mounted} =
               LiveSettings.on_mount(:default, %{}, %{"timezone" => "Etc/UTC"}, socket)

      assert mounted.assigns.time_zone == "Etc/UTC"
      navigation = Navigation.assign(mounted, :settings, [Navigation.root(:settings)])
      assert [%{label: ^label}] = navigation.assigns.breadcrumbs
    end
  end

  test "Swedish navigation keeps the same routes on mobile and desktop" do
    Gettext.with_locale(Translations, "sv", fn ->
      html =
        render_component(&Layouts.sidebar_layout/1,
          current_path: "/manage/inventory",
          inner_block: []
        )

      assert length(Regex.scan(~r/aria-label="Huvudmeny"/, html)) == 2
      assert html =~ "Översikt"
      assert html =~ "Lager"
      assert html =~ ~s(href="/manage/inventory")
      assert html =~ "Försöker återansluta"

      public = render_component(&Layouts.sidebar_layout/1, inner_block: [])
      assert public =~ "Logga in"
      assert public =~ "Återställ lösenord"
    end)
  end

  test "Swedish navigation translates section names and preserves user data" do
    Gettext.with_locale(Translations, "sv", fn ->
      socket = %Socket{assigns: %{__changed__: %{}, live_action: :show}}
      material = %{name: "Steel", sku: "ST-1"}
      trail = [Navigation.root(:inventory), Navigation.resource(:material, material)]
      assigns = Navigation.assign(socket, :inventory, trail).assigns

      assert [%{label: "Lager"}, %{label: "Steel", path: "/manage/inventory/ST-1"}] =
               assigns.breadcrumbs

      assert Enum.any?(assigns.nav_sub_links, &(&1.label == "Förbrukningsprognos"))
    end)
  end

  test "Swedish validation errors interpolate numbers and use both plural forms" do
    Gettext.with_locale(Translations, "sv", fn ->
      assert Utils.translate_error({"can't be blank", []}) == "får inte vara tomt"

      assert Utils.translate_error({"must be less than %{number}", number: 5}) ==
               "måste vara mindre än 5"

      assert Utils.translate_error({"should have %{count} item(s)", count: 1}) ==
               "ska innehålla 1 post"

      assert Utils.translate_error({"should have %{count} item(s)", count: 2}) ==
               "ska innehålla 2 poster"
    end)
  end

  test "English navigation and validation errors retain the original text" do
    Gettext.with_locale(Translations, "en", fn ->
      html =
        render_component(&Layouts.sidebar_layout/1,
          current_path: "/manage/inventory",
          inner_block: []
        )

      assert html =~ "Inventory"
      assert html =~ "Primary navigation"
      assert Utils.translate_error({"can't be blank", []}) == "can't be blank"
    end)
  end
end
