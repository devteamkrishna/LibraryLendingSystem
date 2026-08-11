page 50236 "Lending Loan Card"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "Lending Loan";
    Caption = 'Loan';
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field("Borrower No."; Rec."Borrower No.")
                {
                    ApplicationArea = All;
                }
                field("Loan Date"; Rec."Loan Date")
                {
                    ApplicationArea = All;
                }
                field("Due Date"; Rec."Due Date")
                {
                    ApplicationArea = All;
                }
                field("Return Date"; Rec."Return Date")
                {
                    ApplicationArea = All;
                }
                field(Status; Rec.Status)
                {
                    ApplicationArea = All;
                }
                field(Notes; Rec.Notes)
                {
                    ApplicationArea = All;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(ReturnItem)
            {
                ApplicationArea = All;
                Caption = 'Return Item';
                Image = ReturnOrder;
                ToolTip = 'Marks this loan as returned and puts the item back into available stock.';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LendingMgt: Codeunit "Lending Management";
                begin
                    LendingMgt.ReturnItem(Rec);
                end;
            }
            action(MarkOverdue)
            {
                ApplicationArea = All;
                Caption = 'Mark Overdue';
                Image = Warning;
                ToolTip = 'Marks this active loan as overdue.';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LendingMgt: Codeunit "Lending Management";
                begin
                    LendingMgt.MarkOverdue(Rec);
                end;
            }
            action(MarkLost)
            {
                ApplicationArea = All;
                Caption = 'Mark Lost';
                Image = Error;
                ToolTip = 'Marks this loan''s item as lost and removes it from the catalog''s total quantity.';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LendingMgt: Codeunit "Lending Management";
                begin
                    LendingMgt.MarkLost(Rec);
                end;
            }
        }
    }
}
