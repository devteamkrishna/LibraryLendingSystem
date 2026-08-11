enum 50200 "Lending Loan Status"
{
    Extensible = true;

    value(0; Active)
    {
        Caption = 'Active';
    }
    value(1; Returned)
    {
        Caption = 'Returned';
    }
    value(2; Overdue)
    {
        Caption = 'Overdue';
    }
    value(3; Lost)
    {
        Caption = 'Lost';
    }
}
