defmodule ExSepa.PaymentInformationDebtor do
  alias ExSepa.Validation

  @moduledoc false
  # """
  # Payment Information: Set of characteristics that applies to the debit side of the payment transactions included in the credit transfer initiation.
  # """

  @type sequence_type3_code_atom :: :OneOff | :First | :Recurring | :Final
  @sequence_type3_code_atom [:OneOff, :First, :Recurring, :Final]
  @sequence_type3_code %{OneOff: "OOFF", First: "FRST", Recurring: "RCUR", Final: "FNAL"}

  @enforce_keys [:payment_id, :exec_date, :debtor_id, :debtor_name, :debtor_iban]
  @typedoc false
  @type t :: %__MODULE__{
          payment_id: String.t(),
          exec_date: Date.t(),
          debtor_id: String.t(),
          debtor_name: String.t(),
          debtor_address: ExSepa.Address.t() | nil,
          debtor_iban: String.t(),
          debtor_bic: String.t(),
          sequence_type: sequence_type3_code_atom(),
          credit_transfer_transaction_information: list(ExSepa.CreditTransferTransactionInformation.t()) | nil
        }

  defstruct [
    :payment_id,
    :exec_date,
    :debtor_id,
    :debtor_name,
    :debtor_address,
    :debtor_iban,
    debtor_bic: "",
    sequence_type: :OneOff,
    credit_transfer_transaction_information: []
  ]

  @doc false
  # """
  # Add Payment Information: Set of characteristics that applies to the debit side of the payment transactions included in the credit transfer initiation.

  # The map has the following keys:

  #   * `:payment_id` - Unique identification, as assigned by a sending party, to unambiguously identify the payment information group within the message (maximum length of 35 characters).
  #   * `:exec_date` - The requested execution date of the transaction (ISODate).
  #   * `:debtor_id` - Unique and unambiguous identification of a party (maximum length of 35 characters.).
  #   * `:debtor_name` - The Name of the Debtor (maximum length of 70 characters).
  #   * `:debtor_iban` - The account number (IBAN) of the Debtor.
  #   * `:debtor_bic` - OPTIONAL: BIC code of the Debtor PSP.
  #   * `:sequence_type` - OPTIONAL: Identifies the direct debit sequence, such as one-off, first, recurrent or final ("OOFF", "FRST", "RCUR" or "FNAL").
  #   * `:debtor_address` - OPTIONAL: Structured address. At least `:town_name` and `:country` must be used. More details in `ExSepa.Address`.
  # """
  @spec new(%{
          :payment_id => String.t(),
          :exec_date => any(),
          :debtor_id => String.t(),
          :debtor_name => String.t(),
          :debtor_iban => String.t(),
          optional(atom()) => any()
        }) :: {:error, String.t()} | {:ok, __MODULE__.t()}
  def new(
        %{
          payment_id: payment_id,
          exec_date: %Date{} = exec_date,
          debtor_id: debtor_id,
          debtor_name: debtor_name,
          debtor_iban: debtor_iban
        } = payment_information_debtor
      )
      when is_binary(payment_id) and is_binary(debtor_id) and
             is_binary(debtor_name) and is_binary(debtor_iban) do
    with {:ok, new_payment_id} <- Validation.max_text(:payment_id, payment_id, 35),
         :ok <- Validation.exec_date(exec_date),
         {:ok, new_debtor_id} <- Validation.max_text(:debtor_id, debtor_id, 35),
         {:ok, new_debtor_name} <- Validation.max_text(:debtor_name, debtor_name, 70),
         :ok <- Validation.iban(debtor_iban),
         {:ok, optional_data} <- get_optional_data(payment_information_debtor) do
      {:ok,
       %__MODULE__{
         payment_id: new_payment_id,
         exec_date: exec_date,
         debtor_id: new_debtor_id,
         debtor_name: new_debtor_name,
         debtor_iban: debtor_iban,
         debtor_bic: optional_data.debtor_bic,
         sequence_type: optional_data.sequence_type,
         credit_transfer_transaction_information: optional_data.credit_transfer_transaction_information,
         debtor_address: optional_data.debtor_address
       }}
    end
  end

  def new(
        %{
          payment_id: payment_id,
          exec_date: _exec_date,
          debtor_id: debtor_id,
          debtor_name: debtor_name,
          debtor_iban: debtor_iban
        } = _payment_information_debtor
      )
      when is_binary(payment_id) and is_binary(debtor_id) and
             is_binary(debtor_name) and is_binary(debtor_iban) do
    {:error, "Parameter exec_date must be a date"}
  end

  def new(payment_information_debtor) do
    missing_keys = @enforce_keys -- Map.keys(payment_information_debtor)

    if missing_keys == [] do
      with :ok <-
             Validation.text(
               [
                 {:payment_id, payment_information_debtor[:payment_id]},
                 {:debtor_id, payment_information_debtor[:debtor_id]},
                 {:debtor_name, payment_information_debtor[:debtor_name]},
                 {:debtor_iban, payment_information_debtor[:debtor_iban]}
               ],
               "Parameters must be strings."
             ) do
        {:error, "Something has gone wrong: #{payment_information_debtor}"}
      end
    else
      {:error, "missing keys: " <> Macro.to_string(quote do: unquote(missing_keys))}
    end
  end

  defp get_optional_data(payment_information_debtor) do
    with {:ok, debtor_bic} <- get_debtor_bic(payment_information_debtor),
         {:ok, sequence_type} <- get_sequence_type(payment_information_debtor),
         {:ok, credit_transfer_transaction_information} <- get_credit_transfer_transaction_information(payment_information_debtor),
         {:ok, debtor_address} <-
           ExSepa.Address.get_address(payment_information_debtor, :debtor_address),
         :ok <- Validation.bic(debtor_bic) do
      {:ok,
       %{
         debtor_bic: debtor_bic,
         sequence_type: sequence_type,
         credit_transfer_transaction_information: credit_transfer_transaction_information,
         debtor_address: debtor_address
       }}
    end
  end

  defp get_debtor_bic(payment_information_debtor) do
    case Map.fetch(payment_information_debtor, :debtor_bic) do
      {:ok, debtor_bic} when is_binary(debtor_bic) ->
        {:ok, debtor_bic}

      {:ok, debtor_bic} ->
        Validation.text([{:debtor_bic, debtor_bic}], "Parameters must be strings.")

      :error ->
        {:ok, ""}
    end
  end

  defp get_sequence_type(payment_information_debtor) do
    case Map.fetch(payment_information_debtor, :sequence_type) do
      {:ok, sequence_type} ->
        if sequence_type in @sequence_type3_code_atom,
          do: {:ok, sequence_type},
          else:
            {:error,
             "Parameter sequence_type must be an atom :#{Enum.join(@sequence_type3_code_atom, ", :")}"}

      :error ->
        {:ok, List.first(@sequence_type3_code_atom)}
    end
  end

  defp get_credit_transfer_transaction_information(payment_information_debtor) do
    case Map.fetch(payment_information_debtor, :credit_transfer_transaction_information) do
      {:ok, credit_transfer_transaction_information} when is_list(credit_transfer_transaction_information) ->
        {:ok, credit_transfer_transaction_information}

      :error ->
        {:ok, []}
    end
  end

  @doc false
  # """
  # Converts the sequence type into the corresponding code.
  # """
  def get_sequenz_type_code(sequence_type) do
    @sequence_type3_code[sequence_type]
  end
end

defmodule ExSepa.PaymentInformationDebtorError do
  @moduledoc false
  defexception [:message]
end
