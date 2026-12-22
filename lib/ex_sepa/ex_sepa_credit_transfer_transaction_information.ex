defmodule ExSepa.CreditTransferTransactionInformation do
  @moduledoc false
  # """
  # Credit Transfer Transaction Information: Provides information on the individual transaction(s) included in the message.
  # """
  alias ExSepa.Validation

  @enforce_keys [
    :end_to_end_id,
    :amount,
    :creditor_name,
    :creditor_iban
  ]
  @typedoc false
  @type t :: %__MODULE__{
          end_to_end_id: String.t(),
          amount: float(),
          creditor_name: String.t(),
          creditor_address: ExSepa.Address.t() | nil,
          creditor_iban: String.t(),
          creditor_bic: String.t(),
          category_purpose: String.t(),
          purpose: String.t(),
          ultimate_creditor_name: String.t(),
          remittance_information: String.t()
        }
  defstruct [
    :end_to_end_id,
    :amount,
    :creditor_name,
    :creditor_address,
    :creditor_iban,
    :category_purpose,
    :purpose,
    :ultimate_creditor_name,
    creditor_bic: "",
    remittance_information: ""
  ]

  @doc false
  # """
  # Add Transaction Information: Provides information on the individual transaction(s) included in the message.

  # The map has the following keys:

  #   * `:end_to_end_id` - The Originator’s Reference of the SEPA Credit Transfer Instruction. (maximum length of 35 characters).
  #   * `:amount` - The Amount of the Credit Transfer in euro.
  #   * `:creditor_name` - The Name of the Beneficiary (maximum length of 70 characters).
  #   * `:creditor_iban` - The IBAN of the account of the Beneficiary.
  #   * `:creditor_bic` - OPTIONAL: The BIC code of the Beneficiary PSP.
  #   * `:creditor_address` - OPTIONAL: The address of the Beneficiary. Structured address. At least `:town_name` and `:country` must be used. More details in `ExSepa.Address`.
  #   * `:category_purpose` - OPTIONAL: Category purpose, as published in an external category purpose code list. Specifies the high level purpose of the instruction based on a set of pre-defined categories.
  #   * `:purpose` - OPTIONAL: Underlying reason for the payment transaction, as published in an external purpose code list. Usage: Purpose is used by the end-customers, that is initiating party, (ultimate) debtor, (ultimate) creditor to provide information concerning the nature of the payment. Purpose is a content element, which is not used for processing by any of the agents involved in the payment chain.
  #   * `:ultimate_creditor_name` - OPTIONAL: The Name of the ultimate party that owes an amount of money to the (ultimate) creditor.  (maximum length of 70 characters).
  #   * `:remittance_information` - OPTIONAL: The Remittance Information sent by the Originator to the Beneficiary in the Credit Transfer Instruction. (maximum length of 140 characters).
  # """
  @spec new(%{
          :end_to_end_id => binary(),
          :amount => float(),
          :creditor_name => binary(),
          :creditor_iban => binary(),
          optional(atom()) => any()
        }) :: {:error, String.t()} | {:ok, __MODULE__.t()}
  def new(
        %{
          end_to_end_id: end_to_end_id,
          amount: amount,
          creditor_name: creditor_name,
          creditor_iban: creditor_iban
        } = credit_transfer_transaction_information
      )
      when is_binary(end_to_end_id) and is_float(amount) and
             is_binary(creditor_name) and is_binary(creditor_iban) do
    with {:ok, new_end_to_end_id} <- Validation.max_text(:end_to_end_id, end_to_end_id, 35),
         :ok <- Validation.amount(amount),
         {:ok, new_creditor_name} <- Validation.max_text(:creditor_name, creditor_name, 70),
         :ok <- Validation.iban(creditor_iban),
         {:ok, optional_data} <- get_optional_data(credit_transfer_transaction_information),
         :ok <-
           Validation.address_mandatory(
             String.slice(creditor_iban, 0, 2),
             optional_data.creditor_bic,
             optional_data.creditor_address
           ) do
      {:ok,
       %__MODULE__{
         end_to_end_id: new_end_to_end_id,
         amount: amount,
         creditor_name: new_creditor_name,
         creditor_iban: creditor_iban,
         creditor_bic: optional_data.creditor_bic,
         category_purpose: optional_data.category_purpose,
         purpose: optional_data.purpose,
         ultimate_creditor_name: optional_data.ultimate_creditor_name,
         remittance_information: optional_data.remittance_information,
         creditor_address: optional_data.creditor_address
       }}
    end
  end

  def new(
        %{
          end_to_end_id: end_to_end_id,
          amount: _amount,
          creditor_name: creditor_name,
          creditor_iban: creditor_iban
        } = _credit_transfer_transaction_information
      )
      when is_binary(end_to_end_id) and
             is_binary(creditor_name) and is_binary(creditor_iban) do
    {:error, "amount must be a float(18.2)"}
  end

  def new(credit_transfer_transaction_information) do
    missing_keys = @enforce_keys -- Map.keys(credit_transfer_transaction_information)

    if missing_keys == [] do
      with :ok <-
             Validation.text(
               [
                 {:end_to_end_id, credit_transfer_transaction_information[:end_to_end_id]},
                 {:creditor_name, credit_transfer_transaction_information[:creditor_name]},
                 {:creditor_iban, credit_transfer_transaction_information[:creditor_iban]}
               ],
               "Parameters must be strings."
             ) do
        {:error, "Something has gone wrong: #{credit_transfer_transaction_information}"}
      end
    else
      {:error, "missing keys: " <> Macro.to_string(quote do: unquote(missing_keys))}
    end
  end

  defp get_optional_data(credit_transfer_transaction_information) do
    with {:ok, creditor_bic} <- get_creditor_bic(credit_transfer_transaction_information),
         {:ok, category_purpose} <- get_category_purpose(credit_transfer_transaction_information),
         {:ok, purpose} <- get_purpose(credit_transfer_transaction_information),
         {:ok, ultimate_creditor_name} <- get_ultimate_creditor_name(credit_transfer_transaction_information),
         {:ok, remittance_information} <- get_remittance_information(credit_transfer_transaction_information),
         {:ok, creditor_address} <-
           ExSepa.Address.get_address(credit_transfer_transaction_information, :creditor_address),
         :ok <- Validation.bic(creditor_bic),
         {:ok, new_remittance_information} <-
           Validation.optional_max_text(:remittance_information, remittance_information, 140) do
      {:ok,
       %{
         creditor_bic: creditor_bic,
         category_purpose: category_purpose,
         purpose: purpose,
         ultimate_creditor_name: ultimate_creditor_name,
         remittance_information: new_remittance_information,
         creditor_address: creditor_address
       }}
    end
  end

  defp get_creditor_bic(credit_transfer_transaction_information) do
    case Map.fetch(credit_transfer_transaction_information, :creditor_bic) do
      {:ok, creditor_bic} when is_binary(creditor_bic) ->
        {:ok, creditor_bic}

      {:ok, creditor_bic} ->
        Validation.text([{:creditor_bic, creditor_bic}], "Parameters must be strings.")

      :error ->
        {:ok, ""}
    end
  end

  defp get_category_purpose(credit_transfer_transaction_information) do
    case Map.fetch(credit_transfer_transaction_information, :category_purpose) do
      {:ok, category_purpose} when is_binary(category_purpose) ->
        {:ok, category_purpose}

      {:ok, category_purpose} ->
        Validation.text([{:category_purpose, category_purpose}], "Parameter must be string.")

      :error ->
        {:ok, ""}
    end
  end

  defp get_purpose(credit_transfer_transaction_information) do
    case Map.fetch(credit_transfer_transaction_information, :purpose) do
      {:ok, purpose} when is_binary(purpose) ->
        {:ok, purpose}

      {:ok, purpose} ->
        Validation.text([{:purpose, purpose}], "Parameter must be string.")

      :error ->
        {:ok, ""}
    end
  end

  defp get_ultimate_creditor_name(credit_transfer_transaction_information) do
    case Map.fetch(credit_transfer_transaction_information, :ultimate_creditor_name) do
      {:ok, ultimate_creditor_name} when is_binary(ultimate_creditor_name) ->
        {:ok, ultimate_creditor_name}

      {:ok, ultimate_creditor_name} ->
        Validation.text([{:ultimate_creditor_name, ultimate_creditor_name}], "Parameter must be string.")

      :error ->
        {:ok, ""}
    end
  end

  defp get_remittance_information(credit_transfer_transaction_information) do
    case Map.fetch(credit_transfer_transaction_information, :remittance_information) do
      {:ok, remittance_information} when is_binary(remittance_information) ->
        {:ok, remittance_information}

      {:ok, remittance_information} ->
        Validation.text(
          [{:remittance_information, remittance_information}],
          "Parameters must be strings."
        )

      :error ->
        {:ok, ""}
    end
  end
end

defmodule ExSepa.CreditTransferTransactionInformationError do
  @moduledoc false
  defexception [:message]
end
