page 50235 "Lending Loan List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Lending Loan";
    CardPageId = "Lending Loan Card";
    Caption = 'Loans';
    InsertAllowed = false;

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                }
                field("Item No."; Rec."Item No.")
                {
                    ApplicationArea = All;
                }
                field("Item Description"; Rec."Item Description")
                {
                    ApplicationArea = All;
                }
                field("Borrower No."; Rec."Borrower No.")
                {
                    ApplicationArea = All;
                }
                field("Borrower Name"; Rec."Borrower Name")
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
                    StyleExpr = StatusStyleExpr;
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(CheckOutItem)
            {
                ApplicationArea = All;
                Caption = 'Check Out Item';
                Image = NewOrder;
                ToolTip = 'Opens a dialog to check out an item to a borrower, then creates the loan.';
                Promoted = true;
                PromotedCategory = New;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Buffer: Record "Lending CheckOut Buffer" temporary;
                    CheckOutPage: Page "Lending Check Out";
                    Loan: Record "Lending Loan";
                    LendingMgt: Codeunit "Lending Management";
                begin
                    CheckOutPage.SetDefaults();
                    if CheckOutPage.RunModal() = Action::OK then begin
                        CheckOutPage.GetBuffer(Buffer);
                        LendingMgt.CheckOut(Buffer."Item No.", Buffer."Borrower No.", Buffer."Loan Date", Loan);
                        CurrPage.Update(false);
                        Message(CheckedOutMsg, Loan."Entry No.");
                    end;
                end;
            }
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
            action(RefreshOverdueStatuses)
            {
                ApplicationArea = All;
                Caption = 'Refresh Overdue Statuses';
                Image = RefreshLines;
                ToolTip = 'Scans all active loans and marks any that are past their due date (plus grace days) as Overdue.';
                Promoted = true;
                PromotedCategory = Process;

                trigger OnAction()
                var
                    LendingMgt: Codeunit "Lending Management";
                    UpdatedCount: Integer;
                begin
                    UpdatedCount := LendingMgt.RefreshOverdueStatuses();
                    Message(RefreshedMsg, UpdatedCount);
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        SetStatusStyle();
    end;

    local procedure SetStatusStyle()
    begin
        case Rec.Status of
            Rec.Status::Active:
                StatusStyleExpr := 'Favorable';
            Rec.Status::Overdue:
                StatusStyleExpr := 'Unfavorable';
            Rec.Status::Lost:
                StatusStyleExpr := 'Unfavorable';
            Rec.Status::Returned:
                StatusStyleExpr := 'Subordinate';
            else
                StatusStyleExpr := '';
        end;
    end;

    var
        StatusStyleExpr: Text;
        RefreshedMsg: Label '%1 loan(s) were updated to Overdue.', Comment = '%1 = number of loans updated';
        CheckedOutMsg: Label 'Checked out successfully. Loan Entry No. %1 was created.', Comment = '%1 = the new loan entry number';
}
