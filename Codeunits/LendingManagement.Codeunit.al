codeunit 50220 "Lending Management"
{
    procedure CheckOut(ItemNo: Code[20]; BorrowerNo: Code[20]; LoanDate: Date; var Loan: Record "Lending Loan")
    begin
        Loan.Init();
        Loan."Item No." := ItemNo;
        Loan."Borrower No." := BorrowerNo;
        Loan."Loan Date" := LoanDate;
        // The table's OnInsert trigger validates the item/borrower, defaults
        // the Due Date, sets Status to Active, and decrements Available
        // Quantity - so a loan created here and one created directly on the
        // Loan Card page go through the exact same logic.
        Loan.Insert(true);
    end;

    procedure ReturnItem(var Loan: Record "Lending Loan")
    var
        Item: Record "Lending Item";
    begin
        if not (Loan.Status in [Loan.Status::Active, Loan.Status::Overdue]) then
            Error(CannotReturnErr, Format(Loan.Status));

        Loan."Return Date" := Today();
        Loan.Status := Loan.Status::Returned;
        Loan.Modify(true);

        if Item.Get(Loan."Item No.") then begin
            Item."Available Quantity" += 1;
            if Item."Available Quantity" > Item."Total Quantity" then
                Item."Available Quantity" := Item."Total Quantity";
            Item.Modify(true);
        end;
    end;

    procedure MarkOverdue(var Loan: Record "Lending Loan")
    begin
        if Loan.Status <> Loan.Status::Active then
            Error(CannotMarkOverdueErr, Format(Loan.Status));

        Loan.Status := Loan.Status::Overdue;
        Loan.Modify(true);
    end;

    procedure MarkLost(var Loan: Record "Lending Loan")
    var
        Item: Record "Lending Item";
    begin
        if Loan.Status = Loan.Status::Returned then
            Error(CannotMarkLostErr);

        Loan.Status := Loan.Status::Lost;
        Loan.Modify(true);

        // A lost item is removed from circulation entirely - it was already
        // excluded from Available Quantity when checked out, so here we
        // just reduce the Total Quantity to match reality on the shelf.
        if Item.Get(Loan."Item No.") then
            if Item."Total Quantity" > 0 then begin
                Item."Total Quantity" -= 1;
                Item.Modify(true);
            end;
    end;

    procedure RefreshOverdueStatuses(): Integer
    var
        Loan: Record "Lending Loan";
        Setup: Record "Lending Setup";
        UpdatedCount: Integer;
    begin
        Setup.GetSetup();

        Loan.SetRange(Status, Loan.Status::Active);
        Loan.SetFilter("Due Date", '<%1', Today() - Setup."Overdue Grace Days");
        if Loan.FindSet(true) then
            repeat
                MarkOverdue(Loan);
                UpdatedCount += 1;
            until Loan.Next() = 0;

        exit(UpdatedCount);
    end;

    var
        CannotReturnErr: Label 'Cannot return a loan that is currently %1.', Comment = '%1 = current loan status';
        CannotMarkOverdueErr: Label 'Cannot mark a loan that is currently %1 as Overdue. Only Active loans can become Overdue.', Comment = '%1 = current loan status';
        CannotMarkLostErr: Label 'Cannot mark an already returned loan as Lost.';
}
