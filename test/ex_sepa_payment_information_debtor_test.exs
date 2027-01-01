defmodule ExSepaPaymentInformationDebtorTest do
  use ExUnit.Case, async: true
  import ExSepa, only: [get_eea_iban_country_codes: 0]
  doctest ExSepa.PaymentInformationDebtor

  describe "ExSepa.PaymentInformationDebtor new" do
    test "ok" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban
                }}
    end

    test "with BIC - ok" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               debtor_bic: "BANKDEFFXXX"
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  debtor_bic: "BANKDEFFXXX"
                }}
    end

    test "with address - ok" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      city = Faker.Address.city()
      country_codes = Enum.drop(get_eea_iban_country_codes(), -1)

      country =
        Enum.at(country_codes, Faker.Random.Elixir.random_between(0, length(country_codes) - 1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               debtor_address: %{town_name: city, country: country}
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  debtor_address: %ExSepa.Address{town_name: city, country: country}
                }}
    end

    test "error: wrong payment_id 1" do
      payment_id = Faker.Util.format("%3A-ID-%#{Faker.random_between(35, 50)}d")
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "payment_id: Maximum length of 35 characters"}
    end

    test "error: wrong payment_id 2" do
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: 00_000_001,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "Parameters must be strings. - payment_id: must be UTF-8 encoded binary"}
    end

    test "error: empty payment_id" do
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "",
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "payment_id: Minimum length of 1 characters"}
    end

    test "error: payment_id not set" do
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "missing keys: [:payment_id]"}
    end

    test "ok: date today" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today()
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban
                }}
    end

    test "error: wrong date (format)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = "text"
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "Parameter exec_date must be a date"}
    end

    test "error: wrong date (date in the past)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(-1)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "The execution date must be in the future."}
    end

    test "error: wrong date (empty field)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = nil
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "Parameter exec_date must be a date"}
    end

    test "error: wrong date (missing field)" do
      payment_id = Faker.Gov.Us.ein()
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "missing keys: [:exec_date]"}
    end

    test "error: wrong Name 1" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)

      debtor_name =
        Faker.Util.format(
          "%1A%#{Faker.random_between(34, 40)}a %1A%#{Faker.random_between(34, 40)}a"
        )

      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "debtor_name: Maximum length of 70 characters"}
    end

    test "error: wrong Name 2" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Date.utc_today() |> Date.add(3)
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "Parameters must be strings. - debtor_name: must be UTF-8 encoded binary"}
    end

    test "error: wrong Name 3 (character set)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = "René Rast"
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "debtor_name: These characters are not part of the pattern test: é"}
    end

    test "error: empty Name" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = ""
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) ==
               {:error, "debtor_name: Minimum length of 1 characters"}
    end

    test "error: wrong IBAN 1" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Util.format("%2A%2d%#{Faker.random_between(2, 40)}d")

      # could be {:error, :invalid_country} or {:error, :invalid_length}
      assert match?(
               {:error, _},
               ExSepa.PaymentInformationDebtor.new(%{
                 payment_id: payment_id,
                 exec_date: exec_date,
                 debtor_name: debtor_name,
                 debtor_iban: debtor_iban
               })
             )
    end

    test "error: wrong IBAN 2" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: 123_456_789
             }) ==
               {:error, "Parameters must be strings. - debtor_iban: must be UTF-8 encoded binary"}
    end

    test "error: wrong IBAN 3" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: Faker.Gov.Us.ein(),
               exec_date: Date.utc_today() |> Date.add(3),
               debtor_name: Faker.Team.name(),
               debtor_iban: "XX17332500251161415500"
             }) ==
               {:error, :invalid_country}
    end

    test "with BIC - error: wrong BIC 1" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               debtor_bic: "Foo"
             }) ==
               {:error, "BIC is not valid"}
    end

    test "with BIC - error: wrong BIC 2" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               debtor_bic: 123
             }) ==
               {:error, "Parameters must be strings. - debtor_bic: must be UTF-8 encoded binary"}
    end

    test "error: missing key :debtor_iban" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: Faker.Gov.Us.ein(),
               exec_date: Date.utc_today() |> Date.add(3),
               debtor_name: Faker.Team.name()
             }) ==
               {:error, "missing keys: [:debtor_iban]"}
    end

    test "error: empty string :debtor_iban" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: Faker.Gov.Us.ein(),
               exec_date: Date.utc_today() |> Date.add(3),
               debtor_name: Faker.Team.name(),
               debtor_iban: ""
             }) ==
               {:error, "debtor_iban: Minimum length of 1 characters"}
    end

    test "ok: valid category purpose code" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: "BONU"
             })
             |> elem(0) == :ok
    end

    test "ok: valid category purpose proprietary" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: "a proprietary category purpose"
             })
             |> elem(0) == :ok
    end

    test "error: invalid category purpose code" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: "XXXX"
             }) == {:error, "Given category purpose is not a valid code."}
    end

    test "error: non-string category purpose" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: 123
             }) ==
               {:error,
                "Parameters must be strings. - category_purpose: must be UTF-8 encoded binary"}
    end

    test "error: category purpose too long" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose:
                 "this category purpose is too long and exceeds the maximum length of 35 characters"
             }) ==
               {:error,
                "Given category purpose is not a valid code and too long for a proprietary value."}
    end

    test "error: empty category purpose code" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: ""
             }) == {:error, "Given category purpose is not a valid code."}
    end

    test "ok: with UltimateDebtor name" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      ultimate_debtor_name = Faker.Team.name()

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               ultimate_debtor_name: ultimate_debtor_name
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  ultimate_debtor_name: ultimate_debtor_name
                }}
    end

    test "error: wrong UltmtDbtr Name 1 (too long)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      ultimate_debtor_name =
        Faker.Util.format(
          "%1A%#{Faker.random_between(34, 40)}a %1A%#{Faker.random_between(34, 40)}a"
        )

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               ultimate_debtor_name: ultimate_debtor_name
             }) == {:error, "ultimate_debtor_name: Maximum length of 70 characters"}
    end

    test "error: wrong UltmtDbtr Name 2 (no String)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      ultimate_debtor_name = Date.utc_today() |> Date.add(3)

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               ultimate_debtor_name: ultimate_debtor_name
             }) ==
               {:error,
                "Parameters must be strings. - ultimate_debtor_name: must be UTF-8 encoded binary"}
    end

    test "error: wrong UltmtDbtr Name 3 (character set)" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      ultimate_debtor_name = "René Rast"

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               ultimate_debtor_name: ultimate_debtor_name
             }) ==
               {:error,
                "ultimate_debtor_name: These characters are not part of the pattern test: é"}
    end

    test "error: empty UltmtDbtr Name" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      ultimate_debtor_name = ""

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               ultimate_debtor_name: ultimate_debtor_name
             }) ==
               {:error, "ultimate_debtor_name: Minimum length of 1 characters"}
    end

    test "ok with BtchBookg true" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      batch_booking = true

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               batch_booking: batch_booking
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  batch_booking: batch_booking
                }}
    end

    test "ok with BtchBookg false" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      batch_booking = false

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               batch_booking: batch_booking
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  batch_booking: batch_booking
                }}
    end

    test "error: BtchBookg no boolean" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      batch_booking = 123

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               batch_booking: batch_booking
             }) ==
               {:error, "Parameter batch_booking must be a boolean"}
    end

    test "ok with instant payment true" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      instant_payment = true

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               instant_payment: instant_payment
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  instant_payment: instant_payment
                }}
    end

    test "ok with instant payment false" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      instant_payment = false

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               instant_payment: instant_payment
             }) ==
               {:ok,
                %ExSepa.PaymentInformationDebtor{
                  payment_id: payment_id,
                  exec_date: exec_date,
                  debtor_name: debtor_name,
                  debtor_iban: debtor_iban,
                  instant_payment: instant_payment
                }}
    end

    test "error: instant payment no boolean" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today() |> Date.add(3)
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))
      instant_payment = 123

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban,
               instant_payment: instant_payment
             }) ==
               {:error, "Parameter instant_payment must be a boolean"}
    end
  end
end
