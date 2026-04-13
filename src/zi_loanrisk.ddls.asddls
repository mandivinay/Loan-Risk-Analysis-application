@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Loan Risk Interface View'
define root view entity ZI_LoanRisk
  as select from zloan_risk
{
  key loan_id        as LoanID,
      customer_name  as CustomerName,
      
      @Semantics.amount.currencyCode: 'CurrencyCode'
      loan_amount    as LoanAmount,
      
      currency_code  as CurrencyCode,
      risk_score     as RiskScore,
      approval_status as ApprovalStatus
}
