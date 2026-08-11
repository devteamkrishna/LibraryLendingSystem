table 50213 "Lending Loan"
{
    Caption = 'Loan';
    DataClassification = CustomerContent;
    LookupPageId = "Lending Loan List";
    DrillDownPageId = "Lending Loan List";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = CustomerContent;
            AutoIncrement = true;
            Editable = false;
        }
        field(2; "Item No."; Code[20])
        {
            Caption = 'Item No.';
            TableRelation = "Lending Item";
            DataClassification = CustomerContent;
        }
        field(3; "Item Description"; Text[100])
        {
            Caption = 'Item Description';
            FieldClass = FlowField;
            CalcFormula = lookup("Lending Item".Description where("No." = field("Item No.")));
            Editable = false;
        }
        field(4; "Borrower No."; Code[20])
        {
            Caption = 'Borrower No.';
            TableRelation = "Lending Borrower";
            DataClassification = CustomerContent;
        }
        field(5; "Borrower Name"; Text[100])
        {
            Caption = 'Borrower Name';
            FieldClass = FlowField;
            CalcFormula = lookup("Lending Borrower".Name where("No." = field("Borrower No.")));
            Editable = false;
        }
        field(6; "Loan Date"; Date)
        {
            Caption = 'Loan Date';
            DataClassification = CustomerContent;
        }
        field(7; "Due Date"; Date)
        {
            Caption = 'Due Date';
            DataClassification = CustomerContent;
        }
        field(8; "Return Date"; Date)
        {
            Caption = 'Return Date';
            DataClassification = CustomerContent;
        }
        field(9; Status; Enum "Lending Loan Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(10; Notes; Text[250])
        {
            Caption = 'Notes';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(ItemStatus; "Item No.", Status)
        {
        }
        key(BorrowerStatus; "Borrower No.", Status)
        {
        }
    }

    trigger OnInsert()
    begin
        ValidateAndPrepareCheckOut();
    end;

    local procedure ValidateAndPrepareCheckOut()
    var
        Item: Record "Lending Item";
        Borrower: Record "Lending Borrower";
        Setup: Record "Lending Setup";
    begin
        if not Item.Get("Item No.") then
            Error(ItemNotFoundErr, "Item No.");
        if Item.Blocked then
            Error(ItemBlockedErr, Item."No.");
        if Item."Available Quantity" <= 0 then
            Error(NoneAvailableErr, Item."No.", Item.Description);

        if not Borrower.Get("Borrower No.") then
            Error(BorrowerNotFoundErr, "Borrower No.");
        if Borrower.Blocked then
            Error(BorrowerBlockedErr, Borrower."No.", Borrower.Name);

        if "Loan Date" = 0D then
            "Loan Date" := Today();

        Setup.GetSetup();
        if "Due Date" = 0D then
            "Due Date" := "Loan Date" + Setup."Default Loan Period (Days)";

        Status := Status::Active;

        Item."Available Quantity" -= 1;
        Item.Modify(true);
    end;

    var
        ItemNotFoundErr: Label 'Item %1 does not exist.', Comment = '%1 = item number';
        ItemBlockedErr: Label 'Item %1 is blocked and cannot be checked out.', Comment = '%1 = item number';
        NoneAvailableErr: Label 'There are no available copies of item %1 (%2) to check out.', Comment = '%1 = item number, %2 = item description';
        BorrowerNotFoundErr: Label 'Borrower %1 does not exist.', Comment = '%1 = borrower number';
        BorrowerBlockedErr: Label 'Borrower %1 (%2) is blocked and cannot check out items.', Comment = '%1 = borrower number, %2 = borrower name';
}
