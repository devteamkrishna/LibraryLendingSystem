table 50214 "Lending CheckOut Buffer"
{
    Caption = 'Check Out Buffer';
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = SystemMetadata;
        }
        field(2; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = "Lending Item";
            DataClassification = SystemMetadata;
        }
        field(3; "Borrower No."; Code[20])
        {
            Caption = 'Borrower No.';
            TableRelation = "Lending Borrower";
            DataClassification = SystemMetadata;
        }
        field(4; "Loan Date"; Date)
        {
            Caption = 'Loan Date';
            DataClassification = SystemMetadata;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }
}
