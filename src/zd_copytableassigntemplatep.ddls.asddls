@EndUserText.label: 'Copy Table assign template ID & Series ID'
define abstract entity ZD_CopyTableAssignTemplateP
{
  @EndUserText.label: 'New Company Code'
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Companycode' )
  Companycode : BUKRS;
  @EndUserText.label: 'New Business Place'
  @UI.defaultValue: #( 'ELEMENT_OF_REFERENCED_ENTITY: Businessplace' )
  Businessplace : BUPLA;
}
