defmodule ExSepaValidationTest do
  use ExUnit.Case, async: true
  doctest ExSepa.Validation

  describe "ExSepa.Validation" do
    test "Test" do
      assert ExSepa.Validation.address_mandatory("DE", "", nil) == :ok
    end

    test "accepts a valid category purpose" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: "BONU"
             }) |> elem(0) == :ok
    end

    test "rejects an invalid category purpose" do
      assert ExSepa.PaymentInformationDebtor.new(%{
               payment_id: "Pmt-ID-001",
               exec_date: Date.add(Date.utc_today(), 5),
               debtor_name: "Debtor Name",
               debtor_iban: "DE87200500001234567890",
               category_purpose: "XXXX"
             }) == {:error, "Given category purpose is not a valid code."}
    end

    test "rejects a non-string category purpose" do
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
  end
end
