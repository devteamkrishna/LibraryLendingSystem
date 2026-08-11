permissionset 50240 "Lending Admin"
{
    Assignable = true;
    Caption = 'Lending Admin';
    Permissions =
        table "Lending Setup" = X,
        table "Lending Item" = X,
        table "Lending Borrower" = X,
        table "Lending Loan" = X,
        table "Lending CheckOut Buffer" = X,
        codeunit "Lending Management" = X,
        codeunit "Lending Install" = X,
        codeunit "Lending Demo Data Installer" = X,
        page "Lending Setup" = X,
        page "Lending Item List" = X,
        page "Lending Item Card" = X,
        page "Lending Borrower List" = X,
        page "Lending Borrower Card" = X,
        page "Lending Loan List" = X,
        page "Lending Loan Card" = X,
        page "Lending Check Out" = X;
}
