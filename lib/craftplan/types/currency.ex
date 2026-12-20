defmodule Craftplan.Types.Currency do
  @moduledoc false
  use Ash.Type.Enum,
    values:
      Money.Currency.known_current_currencies() ++
        Keyword.keys(Application.compile_env(:ex_money, :custom_currencies, []))
end
