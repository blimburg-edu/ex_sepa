defmodule ExSepa.CreditTransfer do
  @moduledoc """
  This library is based on the structure of the SEPA Credit Transfer Scheme.
  It's sent by the initiating party to the debtor bank.
  It's used to request movement of funds from the debtor account to a creditor.

  ## Example 1

      # 1) Create a new direct debit initiation message.
      direct_debit = ExSepa.DirectDebit.new(
        %{msg_id: "Msg-ID-001",
        initiating_party_name: "Initiating Party"})

      # 2) Add at least one payment information.
      direct_debit =
        ExSepa.DirectDebit.add_payment_information_debtor(
          direct_debit,
          %{payment_id: "Payment-ID-0001",
          due_date: Date.utc_today() |> Date.add(5),
          creditor_id: "DE00ZZZ00099999999",
          creditor_name: "Creditor Name",
          creditor_iban: "DE87200500001234567890"})

      # 3) Add at least one transaction information to each payment information.
      direct_debit =
        ExSepa.DirectDebit.add_credit_transfer_transaction_information(
          direct_debit,
          "Payment-ID-0001",
          %{end_to_end_id: "EndToEndId-0001",
            amount: 100.01,
            mandate_id: "Mandate-Id-01",
            mandate_signing_date: ~D[2021-01-21],
            debtor_name: "Debtor Name",
            debtor_iban: "DE88100900001234567892",
            remittance_information: "Invoice Example 0001"})

      # 4) Receive the SEPA compliant XML message as a string.
      ExSepa.DirectDebit.to_xml(direct_debit)

  ## Example 2

      # Use the pipe operator
      ExSepa.DirectDebit.new(%{msg_id: "Msg-ID-002",
        initiating_party_name: "Initiating Party"})
        |> ExSepa.DirectDebit.add_payment_information_debtor(
          %{payment_id: "Payment-ID-0002",
            due_date: Date.utc_today() |> Date.add(5),
            creditor_id: "DE00ZZZ00099999999",
            creditor_name: "Creditor Name",
            creditor_iban: "DE87200500001234567890"})
        |> ExSepa.DirectDebit.add_credit_transfer_transaction_information(
          "Payment-ID-0002",
          %{end_to_end_id: "EndToEndId-0002",
            amount: 100.01,
            mandate_id: "Mandate-Id-02",
            mandate_signing_date: ~D[2022-02-22],
            debtor_name: "Debtor Name",
            debtor_iban: "NL62PXVC6402395035",
            remittance_information: "Invoice Example 0002"})
        |> ExSepa.DirectDebit.to_xml()

  ## Example 3

      # With debtor address
      ExSepa.DirectDebit.new(%{msg_id: "Msg-ID-003",
        initiating_party_name: "Initiating Party"})
        |> ExSepa.DirectDebit.add_payment_information_debtor(
          %{payment_id: "Payment-ID-0003",
            due_date: Date.utc_today() |> Date.add(5),
            creditor_id: "DE00ZZZ00099999999",
            creditor_name: "Creditor Name",
            creditor_iban: "DE87200500001234567890"})
        |> ExSepa.DirectDebit.add_credit_transfer_transaction_information(
          "Payment-ID-0003",
          %{end_to_end_id: "EndToEndId-0003",
            amount: 100.01,
            mandate_id: "Mandate-Id-03",
            mandate_signing_date: ~D[2023-03-23],
            debtor_name: "Debtor Name",
            debtor_iban: "AD6510434606G73BA76MI9TE",
            debtor_bic: "CASBADADXXX",
            debtor_address: %{town_name: "Andorra la Vella", country: "AD"},
            remittance_information: "Invoice Example 0003"})
        |> ExSepa.DirectDebit.to_xml()
  """

  @enforce_keys [:group_header]
  @typedoc false
  @type t :: %__MODULE__{
          group_header: ExSepa.GroupHeader.t(),
          payment_information_debtor: list(ExSepa.PaymentInformationDebtor.t()) | nil
        }
  defstruct [:group_header, :payment_information_debtor]

  @doc """
  Creates a new Credit Transfer with a `Unique Message Id` and `Initiating Party Name`.

  The map has to contain the following keys:
    * `:msg_id` - Point to point reference, as assigned by the instructing party, and sent to the next party in the chain to unambiguously identify the message. Usage: The instructing party has to make sure that MessageIdentification is unique per instructed party for a pre-agreed period.
    * `:initiating_party_name` - Party that initiates the payment. Name by which a party is known and which is usually used to identify that party. Usage: Usage: This can either be the debtor or the party that initiates the credit transfer on behalf of the debtor.
  """
  @spec new(%{msg_id: String.t(), initiating_party_name: String.t()}) :: ExSepa.CreditTransfer.t()
  def new(group_header) do
    case ExSepa.GroupHeader.new(group_header) do
      {:ok, group_header} ->
        %__MODULE__{group_header: group_header}

      {:error, e} ->
        raise ExSepa.GroupHeaderError, message: e
    end
  end

  @doc """
  Add Payment Information: Set of characteristics that applies to the debit side of the payment transactions included in the credit transfer initiation

  The map has the following keys:

    * `:payment_id` - Unique identification, as assigned by a sending party, to unambiguously identify the payment information group within the message. (maximum length of 35 characters).
    * `:exec_date` - Requested Execution Date. Date at which the initiating party requests the clearing agent to process the payment. (ISODate).
    * `:debtor_id` - Unique and unambiguous identification of a party (maximum length of 35 characters).
    * `:debtor_name` - The Name of the debtor (maximum length of 70 characters).
    * `:debtor_iban` - The account number (IBAN) of the debtor.
    * `:debtor_bic` - OPTIONAL: BIC code of the debtor PSP.
    * `:ultimate_debtor_name` - OPTIONAL: The name of the ultimate debtor (maximum length of 70 characters).
    * `:batch_booking` - OPTIONAL: If present and contains ‘true’, batch booking is requested. If present and contains ‘false’, booking per transaction is requested. If element is not present, pre-agreed customer-to-PSP conditions apply.
    * `:instant_payment` - OPTIONAL: If present and contains ‘true’, instant payment is requested. If present and contains ‘false’, or if the element is not present, regular payment will be used.
    * `:category_purpose` - OPTIONAL: Category purpose, as published in an external category purpose code list. Specifies the high level purpose of the instruction based on a set of pre-defined categories.
    * `:sequence_type` - OPTIONAL: Identifies the direct debit sequence, such as one-off, first, recurrent or final ("OOFF", "FRST", "RCUR" or "FNAL"). The default is 'one-off'.
    * `:debtor_address` - OPTIONAL: Structured address. At least `:town_name` and `:country` must be used. More details in `ExSepa.Address`.
  """
  @spec add_payment_information_debtor(ExSepa.CreditTransfer.t(), %{
          :payment_id => String.t(),
          :exec_date => Date.t(),
          :debtor_id => String.t(),
          :debtor_name => String.t(),
          :debtor_iban => String.t(),
          optional(atom()) => any()
        }) :: ExSepa.CreditTransfer.t()
  def add_payment_information_debtor(
        %ExSepa.CreditTransfer{} = initiation,
        payment_information_debtor
      )
      when is_map(payment_information_debtor) do
    case ExSepa.PaymentInformationDebtor.new(payment_information_debtor) do
      {:ok, ok_payment_information_debtor} ->
        if initiation.payment_information_debtor == nil do
          %__MODULE__{initiation | payment_information_debtor: [ok_payment_information_debtor]}
        else
          case Enum.filter(
                 initiation.payment_information_debtor,
                 &(&1.payment_id == ok_payment_information_debtor.payment_id)
               ) do
            [] ->
              %__MODULE__{
                initiation
                | payment_information_debtor: [
                    ok_payment_information_debtor | initiation.payment_information_debtor
                  ]
              }

            _ ->
              raise ExSepa.PaymentInformationDebtorError,
                message: "payment_id: #{ok_payment_information_debtor.payment_id} already exists"
          end
        end

      {:error, e} ->
        raise ExSepa.PaymentInformationDebtorError, message: e
    end
  end

  @doc """
  Add Credit Transfer Transaction Information: Provides information on the individual transaction included in the message.

  The map has the following keys:

    * `:end_to_end_id` - Unique identification assigned by the initiating party to unambiguously identify the transaction (maximum length of 35 characters).
    * `:amount` - The Amount of the Credit Transfer in Euro.
    * `:creditor_name` - The Name of the Beneficiary (maximum length of 70 characters).
    * `:creditor_iban` - The IBAN of the account of the Beneficiary.
    * `:creditor_bic` - OPTIONAL: The BIC of the account of the Beneficiary.
    * `:creditor_address` - OPTIONAL: The address of the Beneficiary. Structured address. At least `:town_name` and `:country` must be used. More details in `ExSepa.Address`.
    * `:purpose` - OPTIONAL: Underlying reason for the payment transaction, as published in an external purpose code list. Usage: Purpose is used by the end-customers, that is initiating party, (ultimate) debtor, (ultimate) creditor to provide information concerning the nature of the payment. Purpose is a content element, which is not used for processing by any of the agents involved in the payment chain.
    * `:ultimate_creditor_name` - OPTIONAL: The Name of the ultimate party that owes an amount of money to the (ultimate) creditor.  (maximum length of 70 characters).
    * `:remittance_information` - OPTIONAL: The Remittance information sent by the Creditor to the Debtor in the Collection (maximum length of 140 characters).
  """
  @spec add_credit_transfer_transaction_information(
          ExSepa.CreditTransfer.t(),
          String.t(),
          %{
            :end_to_end_id => String.t(),
            :amount => float(),
            :creditor_name => String.t(),
            :creditor_iban => String.t(),
            optional(atom()) => any()
          }
        ) :: ExSepa.CreditTransfer.t()
  def add_credit_transfer_transaction_information(
        %ExSepa.CreditTransfer{} = initiation,
        payment_id,
        credit_transfer_transaction_information
      )
      when is_binary(payment_id) and is_map(credit_transfer_transaction_information) do
    if initiation.payment_information_debtor == nil do
      raise ExSepa.CreditTransferTransactionInformationError,
        message:
          "There is no payment information_debtor yet. Please create one using the add_payment_information_debtor command."
    else
      case Enum.filter(initiation.payment_information_debtor, &(&1.payment_id == payment_id)) do
        [] ->
          raise ExSepa.CreditTransferTransactionInformationError,
            message: "payment_id: #{payment_id} does not exists in payment information"

        _ ->
          case ExSepa.CreditTransferTransactionInformation.new(
                 credit_transfer_transaction_information
               ) do
            {:ok, ok_credit_transfer_transaction_information} ->
              %__MODULE__{
                initiation
                | payment_information_debtor:
                    do_find_payment_information_debtor(
                      initiation.payment_information_debtor,
                      payment_id,
                      ok_credit_transfer_transaction_information
                    )
              }

            {:error, e} ->
              raise ExSepa.CreditTransferTransactionInformationError, message: e
          end
      end
    end
  end

  defp do_find_payment_information_debtor(list, pmtInfId, txinf, acc \\ [])
  defp do_find_payment_information_debtor([], _pmtInfId, _txinf, acc), do: acc

  defp do_find_payment_information_debtor(
         [%ExSepa.PaymentInformationDebtor{} = first | rest],
         pmtInfId,
         txinf,
         acc
       ) do
    do_find_payment_information_debtor(rest, pmtInfId, txinf, [
      if first.payment_id == pmtInfId do
        %ExSepa.PaymentInformationDebtor{
          first
          | credit_transfer_transaction_information:
              if(first.credit_transfer_transaction_information == nil,
                do: [txinf],
                else: [txinf | first.credit_transfer_transaction_information]
              )
        }
      else
        first
      end
      | acc
    ])
  end

  @spec to_xml(ExSepa.CreditTransfer.t()) :: String.t()
  @doc """
  Generates the XML data in accordance with the ISO 20022 XML message standard and validates it against the XML Schema.
  """
  def to_xml(%ExSepa.CreditTransfer{} = initiation) do
    xml = ExSepa.CustomerCreditTransferInitiationV09.to_xml(initiation)
    valid_xml(xml)
  end

  defp valid_xml(xml) do
    {:ok, xsddoc} = File.read(Path.expand("./lib/ex_sepa/pain.001.001.09.xsd"))
    {:ok, model} = :erlsom.compile_xsd(xsddoc)

    case :erlsom.scan(xml, model) do
      {:ok, _out, _rest} ->
        xml

      {:error, [{:exception, {:error, message}}, _stack, _received]} ->
        raise ExSepa.CreditTransferXmlError, message: to_string(message)
    end
  end
end

defmodule ExSepa.CreditTransferXmlError do
  @moduledoc false
  defexception [:message]
end
