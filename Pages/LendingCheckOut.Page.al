page 50237 "Lending Check Out"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    Caption = 'Check Out Item';
    SourceTable = "Lending CheckOut Buffer";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field("Item No."; Rec."Item No.")
            {
                ApplicationArea = All;
                ShowMandatory = true;
            }
            field("Borrower No."; Rec."Borrower No.")
            {
                ApplicationArea = All;
                ShowMandatory = true;
            }
            field("Loan Date"; Rec."Loan Date")
            {
                ApplicationArea = All;
                ShowMandatory = true;
            }
        }
    }

    procedure SetDefaults()
    begin
        Rec.Init();
        Rec."Loan Date" := Today();
        Rec.Insert();
    end;

    procedure GetBuffer(var Buffer: Record "Lending CheckOut Buffer" temporary)
    begin
        Buffer := Rec;
    end;
}
