defmodule CraftplanWeb.GettextTest do
  use ExUnit.Case, async: true

  import Phoenix.LiveViewTest

  alias CraftplanWeb.Components.Utils
  alias CraftplanWeb.Layouts
  alias CraftplanWeb.Navigation
  alias Phoenix.LiveView.Socket

  @endpoint CraftplanWeb.Endpoint

  test "Swedish navigation keeps the same routes on mobile and desktop" do
    Gettext.with_locale(CraftplanWeb.Gettext, "sv", fn ->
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
    Gettext.with_locale(CraftplanWeb.Gettext, "sv", fn ->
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
    Gettext.with_locale(CraftplanWeb.Gettext, "sv", fn ->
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
    Gettext.with_locale(CraftplanWeb.Gettext, "en", fn ->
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
