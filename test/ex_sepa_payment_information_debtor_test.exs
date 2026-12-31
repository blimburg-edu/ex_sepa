defmodule ExSepaPaymentInformationDebtorTest do
  use ExUnit.Case, async: true
  import ExSepa, only: [get_eea_iban_country_codes: 0]
  doctest ExSepa.PaymentInformationDebtor

  describe "ExSepa.PaymentInformationDebtor new" do
    # used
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

    # used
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

    # used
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

    # used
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

    # used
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

    test "error: wrong date 1" do
      payment_id = Faker.Gov.Us.ein()
      exec_date = Date.utc_today()
      debtor_name = Faker.Team.name()
      debtor_iban = Faker.Code.Iban.iban(Enum.drop(get_eea_iban_country_codes(), -1))

      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: payment_id,
               exec_date: exec_date,
               debtor_name: debtor_name,
               debtor_iban: debtor_iban
             }) == {:error, "The execution date must be in the future."}
    end

    test "error: wrong date 2" do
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

    # used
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

    # used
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

     # used
    test "error: wrong Name 4 (character set)" do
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

    # used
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

    # used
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

    # used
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

    # used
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

    # used
    test "error: missing key :debtor_iban" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: Faker.Gov.Us.ein(),
               exec_date: Date.utc_today() |> Date.add(3),
               debtor_name: Faker.Team.name()
             }) ==
               {:error, "missing keys: [:debtor_iban]"}
    end

    # used
    test "error: empty string :debtor_iban" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: Faker.Gov.Us.ein(),
               exec_date: Date.utc_today() |> Date.add(3),
               debtor_name: Faker.Team.name(),
               debtor_iban: ""
             }) ==
               {:error, "debtor_iban: Minimum length of 1 characters"}
    end
  end
end
