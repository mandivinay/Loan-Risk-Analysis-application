@EndUserText.label: 'Loan Risk Projection View'
@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
define root view entity ZC_LoanRisk
  provider contract transactional_query
  as projection on ZI_LoanRisk
{
  key LoanID,
      CustomerName,
      
      @Semantics.amount.currencyCode: 'CurrencyCode'
      LoanAmount,
      
      CurrencyCode,
      RiskScore,
      ApprovalStatus
}
