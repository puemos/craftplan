defmodule CraftplanWeb.ManageSettingsInteractionsLiveTest do
  use CraftplanWeb.ConnCase, async: true

  import Phoenix.LiveViewTest

  @tag role: :admin
  test "switching the instance language refreshes the document and persists across mounts", %{
    conn: conn
  } do
    path = ~p"/manage/settings/general"
    default = CraftplanWeb.Gettext.resolve_locale(nil)

    {locale, title, menu, login} =
      if default == "sv" do
        {"en", "General", "Primary navigation", "Log in to workspace"}
      else
        {"sv", "Allmänt", "Huvudmeny", "Logga in på arbetsytan"}
      end

    {:ok, view, _} = live(conn, path)

    assert has_element?(
             view,
             "#settings-form select[name='settings[locale]'] option[value='sv']",
             "Svenska"
           )

    view |> form("#settings-form", settings: %{locale: locale}) |> render_submit()
    assert_redirect(view, path)
    assert Craftplan.Settings.get_settings!().locale == locale
    assert html_response(get(build_conn(), ~p"/"), 200) =~ login
    assert html_response(get(conn, path), 200) =~ ~s(<html lang="#{locale}")

    {:ok, translated, _} = live(conn, path)
    assert has_element?(translated, "#general-settings-title", title)
    assert has_element?(translated, "#settings-form option[value='#{locale}'][selected]")
    assert has_element?(translated, "#mobile-sidebar-panel[aria-label='#{menu}']")

    translated |> form("#settings-form", settings: %{locale: ""}) |> render_submit()
    assert_redirect(translated, path)
    assert is_nil(Craftplan.Settings.get_settings!().locale)
    assert html_response(get(conn, path), 200) =~ ~s(<html lang="#{default}")
  end

  @tag role: :admin
  test "batch sheet notation defaults to ordinary decimals and persists changes", %{
    conn: conn,
    user: user
  } do
    {:ok, view, _} = live(conn, ~p"/manage/settings/general")

    assert has_element?(
             view,
             "#settings-form input[name='settings[batch_sheet_scientific_notation]']:not([checked])"
           )

    view
    |> form("#settings-form", settings: %{batch_sheet_scientific_notation: true})
    |> render_submit()

    assert Craftplan.Settings.get_settings!(actor: user).batch_sheet_scientific_notation
    {:ok, view, _} = live(conn, ~p"/manage/settings/general")

    assert has_element?(
             view,
             "#settings-form input[type=checkbox][name='settings[batch_sheet_scientific_notation]'][checked]"
           )

    view
    |> form("#settings-form", settings: %{batch_sheet_scientific_notation: false})
    |> render_submit()

    refute Craftplan.Settings.get_settings!(actor: user).batch_sheet_scientific_notation
  end

  @tag role: :admin
  test "general settings can be saved", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/manage/settings/general")

    params = %{"settings" => %{"tax_rate" => "0.05"}}

    view
    |> element("#settings-form")
    |> render_submit(params)

    assert render(view) =~ "Settings updated successfully"
  end

  @tag role: :admin
  test "add and delete allergen in settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/manage/settings/allergens")

    view
    |> element("button[phx-click=show_add_modal]")
    |> render_click()

    name = "Allergen-#{System.unique_integer()}"

    view
    |> element("#allergen-form")
    |> render_submit(%{"allergen" => %{"name" => name}})

    assert render(view) =~ name

    # Optional: delete interactions are covered elsewhere; keep add-only here
  end

  @tag role: :admin
  test "add and delete nutritional fact in settings", %{conn: conn} do
    {:ok, view, _html} = live(conn, ~p"/manage/settings/nutritional_facts")

    view
    |> element("button[phx-click=show_modal]")
    |> render_click()

    name = "NF-#{System.unique_integer()}"

    view
    |> element("#nutritional-fact-form")
    |> render_submit(%{"nutritional_fact" => %{"name" => name}})

    assert render(view) =~ name

    # Optional: delete interactions are covered elsewhere; keep add-only here
  end
end
