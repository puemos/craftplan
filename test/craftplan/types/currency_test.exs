defmodule Craftplan.Types.CurrencyTest do
  use ExUnit.Case, async: true

  alias Craftplan.Types.Currency

  test "Nano (XNO) is a supported currency with 30 decimal places" do
    assert :XNO in Currency.values()
    assert {:ok, currency} = Money.Currency.currency_for_code(:XNO)
    assert currency.name == "Nano"
    assert currency.symbol == "Ӿ"
    assert currency.digits == 30
  end

  test "ISO currencies remain supported" do
    assert :USD in Currency.values()
    assert :EUR in Currency.values()
  end
end
