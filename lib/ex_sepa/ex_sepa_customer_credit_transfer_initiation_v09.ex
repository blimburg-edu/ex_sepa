defmodule ExSepa.CustomerCreditTransferInitiationV09 do
  import XmlBuilder

  @moduledoc false
  # """
  # CustomerCreditTransferInitiationV09 (pain.001.001.09)

  # The CustomerCreditTransferInitiation message is sent by the initiating party to the debtor bank.
  # It's used to request movement of funds from the debtor account to a creditor.

  # """

  @doc false
  @spec to_xml(ExSepa.CreditTransfer.t()) :: String.t()
  def to_xml(%ExSepa.CreditTransfer{} = credit_transfer) do
    {info, number_of_transactions, control_sum} =
      do_to_xml({credit_transfer.payment_information_debtor, 0, 0.0})

    xb_document(
      element(:CstmrCdtTrfInitn, nil, [
        credit_transfer.group_header
        |> to_xml_group_header(number_of_transactions, control_sum)
        | info
      ])
    )
  end

  defp do_to_xml({[], number_of_transactions, control_sum}),
    do: {[], number_of_transactions, control_sum}

  defp do_to_xml(
         {[%ExSepa.PaymentInformationDebtor{} = first | rest], number_of_transactions,
          control_sum}
       ) do
    if first.credit_transfer_transaction_information != [] do
      count = length(first.credit_transfer_transaction_information)

      sum =
        Float.round(
          Enum.reduce(
            first.credit_transfer_transaction_information,
            0,
            fn %ExSepa.CreditTransferTransactionInformation{} = v, acc ->
              v.amount + acc
            end
          ) * 1.0,
          2
        )

      {new_rest, new_number_of_transactions, new_control_sum} =
        do_to_xml({rest, number_of_transactions + count, control_sum + sum})

      {[
         to_xml_payment_information_debtor(
           first,
           count,
           sum
         )
         | new_rest
       ], new_number_of_transactions, new_control_sum}
    else
      {new_rest, new_number_of_transactions, new_control_sum} =
        do_to_xml({rest, number_of_transactions, control_sum})

      {[new_rest], new_number_of_transactions, new_control_sum}
    end
  end

  defp xb_document(content) do
    doc =
      document(
        {:Document,
         [
           xmlns: "urn:iso:std:iso:20022:tech:xsd:pain.001.001.09",
           "xmlns:xsi": "http://www.w3.org/2001/XMLSchema-instance",
           "xsi:schemaLocation":
             "urn:iso:std:iso:20022:tech:xsd:pain.001.001.09 pain.001.001.09.xsd"
         ], [content]}
      )

    doc
    |> generate()
  end

  @doc false
  defp to_xml_group_header(
         %ExSepa.GroupHeader{} = group_header,
         number_of_transactions,
         control_sum
       ) do
    element(:GrpHdr, nil, [
      element(:MsgId, nil, group_header.msg_id),
      element(:CreDtTm, nil, DateTime.to_iso8601(DateTime.utc_now(:second))),
      element(:NbOfTxs, nil, number_of_transactions),
      element(:CtrlSum, nil, control_sum),
      element(:InitgPty, nil, [
        element(:Nm, nil, group_header.initiating_party_name)
      ])
    ])
  end

  @doc false
  defp to_xml_payment_information_debtor(
         %ExSepa.PaymentInformationDebtor{} = payment_information_debtor,
         number_of_transactions,
         control_sum
       )
       when is_integer(number_of_transactions) and is_float(control_sum) do
    element(:PmtInf, nil, [
      element(:PmtInfId, nil, payment_information_debtor.payment_id),
      element(:PmtMtd, nil, "TRF"),
      if payment_information_debtor.batch_booking != nil do
        element(:BtchBookg, nil, payment_information_debtor.batch_booking)
      end,
      element(:NbOfTxs, nil, number_of_transactions),
      element(:CtrlSum, nil, control_sum),
      element(:PmtTpInf, nil, [
        element(:SvcLvl, nil, [
          element(:Cd, nil, "SEPA")
        ]),
        if payment_information_debtor.instant_payment == true do
          element(:LclInstrm, nil, [
            element(:Cd, nil, "INST")
          ])
        end,
        if payment_information_debtor.category_purpose != nil do
          element(:CtgyPurp, nil, [
            if String.length(payment_information_debtor.category_purpose) > 4 do
              element(:Prtry, nil, payment_information_debtor.category_purpose)
            else
              element(:Cd, nil, payment_information_debtor.category_purpose)
            end
          ])
        end
      ]),
      element(:ReqdExctnDt, nil, [
        element(:Dt, nil, payment_information_debtor.exec_date)
      ]),
      element(:Dbtr, nil, [
        element(:Nm, nil, payment_information_debtor.debtor_name),
        if payment_information_debtor.debtor_address != nil do
          to_xml_address(payment_information_debtor.debtor_address)
        end
      ]),
      element(:DbtrAcct, nil, [
        element(:Id, nil, [
          element(:IBAN, nil, payment_information_debtor.debtor_iban)
          # SG: OPTIONAL! Type = ActiveOrHistoricCurrencyCode -> Pattern = [A-Z]{3,3}
          # element(:Ccy, nil, cdtrAcctCcy)
        ])
      ]),
      element(:DbtrAgt, nil, [
        element(:FinInstnId, nil, [
          if payment_information_debtor.debtor_bic == "" do
            element(:Othr, nil, [
              element(:Id, nil, "NOTPROVIDED")
            ])
          else
            element(:BICFI, nil, payment_information_debtor.debtor_bic)
          end
        ])
      ]),
      if payment_information_debtor.ultimate_debtor_name != nil do
        element(:UltmtDbtr, nil, [
          element(:Nm, nil, payment_information_debtor.ultimate_debtor_name)
        ])
      end,
      element(:ChrgBr, nil, "SLEV"),
      to_xml_transaction_information(
        payment_information_debtor.credit_transfer_transaction_information
      )
    ])
  end

  @doc false
  @spec to_xml_transaction_information([ExSepa.CreditTransferTransactionInformation.t()]) ::
          list()
  def to_xml_transaction_information([]), do: []

  def to_xml_transaction_information([
        %ExSepa.CreditTransferTransactionInformation{} = first | rest
      ]) do
    [do_to_xml_transaction_information(first) | to_xml_transaction_information(rest)]
  end

  defp do_to_xml_transaction_information(
         %ExSepa.CreditTransferTransactionInformation{} = credit_transfer_transaction_information
       ) do
    element(:CdtTrfTxInf, nil, [
      element(:PmtId, nil, [
        element(
          :EndToEndId,
          nil,
          if credit_transfer_transaction_information.end_to_end_id |> String.trim() == "" do
            "NOTPROVDED"
          else
            credit_transfer_transaction_information.end_to_end_id |> String.trim()
          end
        )
      ]),
      element(:Amt, nil, [
        element(:InstdAmt, %{Ccy: "EUR"}, credit_transfer_transaction_information.amount)
      ]),
      if credit_transfer_transaction_information.creditor_bic != nil do
        element(:CdtrAgt, nil, [
          element(:FinInstnId, nil, [
            element(
              :BICFI,
              nil,
              credit_transfer_transaction_information.creditor_bic |> String.trim()
            )
          ])
        ])
      end,
      element(:Cdtr, nil, [
        element(:Nm, nil, credit_transfer_transaction_information.creditor_name),
        if credit_transfer_transaction_information.creditor_address != nil do
          to_xml_address(credit_transfer_transaction_information.creditor_address)
        end
      ]),
      element(:CdtrAcct, nil, [
        element(:Id, nil, [
          element(:IBAN, nil, credit_transfer_transaction_information.creditor_iban)
        ])
      ]),
      if credit_transfer_transaction_information.ultimate_creditor_name != nil do
        element(:UltmtCdtr, nil, [
          element(:Nm, nil, credit_transfer_transaction_information.ultimate_creditor_name)
        ])
      end,
      if credit_transfer_transaction_information.purpose != nil do
        element(:Purp, nil, [
          element(:Cd, nil, credit_transfer_transaction_information.purpose)
        ])
      end,
      element(:RmtInf, nil, [
        element(:Ustrd, nil, credit_transfer_transaction_information.remittance_information)
      ])
    ])
  end

  @doc false
  @spec to_xml_address(ExSepa.Address.t()) :: {atom(), any(), any()}
  def to_xml_address(%ExSepa.Address{} = address_map) do
    element(:PstlAdr, nil, [
      if address_map.department != nil do
        element(:Dept, nil, address_map.department)
      end,
      if address_map.sub_department != nil do
        element(:SubDept, nil, address_map.sub_department)
      end,
      if address_map.street_name != nil do
        element(:StrtNm, nil, address_map.street_name)
      end,
      if address_map.building_number != nil do
        element(:BldgNb, nil, address_map.building_number)
      end,
      if address_map.building_name != nil do
        element(:BldgNm, nil, address_map.building_name)
      end,
      if address_map.floor != nil do
        element(:Flr, nil, address_map.floor)
      end,
      if address_map.post_box != nil do
        element(:PstBx, nil, address_map.post_box)
      end,
      if address_map.room != nil do
        element(:Room, nil, address_map.room)
      end,
      if address_map.post_code != nil do
        element(:PstCd, nil, address_map.post_code)
      end,
      element(:TwnNm, nil, address_map.town_name),
      if address_map.town_location_name != nil do
        element(:TwnLctnNm, nil, address_map.town_location_name)
      end,
      if address_map.district_name != nil do
        element(:DstrctNm, nil, address_map.district_name)
      end,
      if address_map.country_sub_division != nil do
        element(:CtrySubDvsn, nil, address_map.country_sub_division)
      end,
      element(:Ctry, nil, address_map.country)
    ])
  end
end
