codeunit 50222 "Lending Demo Data Installer"
{
    // All demo data is created inside a single [TryFunction] call. If any
    // step fails partway through, every database change made inside that
    // call is automatically rolled back - so either the complete, related
    // set of demo data is installed, or none of it is.

    procedure InstallDemoData()
    var
        Item: Record "Lending Item";
        ProgressDialog: Dialog;
    begin
        // Fast re-run guard: if the first demo item already exists, the
        // install previously completed successfully (see comment above on
        // why that's a safe assumption), so skip straight out.
        if Item.Get('BOOK001') then begin
            Message('Demo data is already installed.');
            exit;
        end;

        ProgressDialog.Open('Installing demo data...\Step #1######################');

        if not InstallDemoDataSteps(ProgressDialog) then begin
            ProgressDialog.Close();
            Error(InstallFailedErr, GetLastErrorText());
        end;

        ProgressDialog.Close();
        Message(InstallSucceededMsg);
    end;

    [TryFunction]
    local procedure InstallDemoDataSteps(var ProgressDialog: Dialog)
    var
        Setup: Record "Lending Setup";
    begin
        ProgressDialog.Update(1, 'Setup');
        Setup.GetSetup();

        ProgressDialog.Update(1, 'Items');
        CreateItems();

        ProgressDialog.Update(1, 'Borrowers');
        CreateBorrowers();

        ProgressDialog.Update(1, 'Loans');
        CreateLoans();
    end;

    local procedure CreateItems()
    var
        Item: Record "Lending Item";
    begin
        CreateItem(Item, 'BOOK001', 'Clean Code', Item.Category::Book, 3);
        CreateItem(Item, 'BOOK002', 'The Pragmatic Programmer', Item.Category::Book, 2);
        CreateItem(Item, 'EQP001', 'DSLR Camera', Item.Category::Equipment, 2);
        CreateItem(Item, 'EQP002', 'Projector', Item.Category::Equipment, 1);
        CreateItem(Item, 'ELEC001', 'Laptop - Dell XPS', Item.Category::Electronics, 3);
        CreateItem(Item, 'FURN001', 'Folding Table', Item.Category::Furniture, 4);

        // A blocked item, to demonstrate that blocked items can exist in the
        // catalog but cannot be checked out.
        CreateItem(Item, 'ELEC002', 'Old Tablet (Retired)', Item.Category::Electronics, 0);
        if Item.Get('ELEC002') then begin
            Item.Blocked := true;
            Item.Modify(true);
        end;
    end;

    local procedure CreateItem(var Item: Record "Lending Item"; ItemNo: Code[20]; Description: Text[100]; Category: Enum "Lending Item Category"; TotalQuantity: Integer)
    begin
        if Item.Get(ItemNo) then
            exit;

        Item.Init();
        Item."No." := ItemNo;
        Item.Description := Description;
        Item.Category := Category;
        Item.Validate("Total Quantity", TotalQuantity);
        Item.Insert(true);
    end;

    local procedure CreateBorrowers()
    var
        Borrower: Record "Lending Borrower";
    begin
        CreateBorrower(Borrower, 'BOR001', 'Asha Mehta', 'asha.mehta@example.com', 'Engineering', false);
        CreateBorrower(Borrower, 'BOR002', 'Raj Kumar', 'raj.kumar@example.com', 'Marketing', false);
        CreateBorrower(Borrower, 'BOR003', 'Priya Singh', 'priya.singh@example.com', 'HR', false);
        // A blocked borrower, to demonstrate that a blocked borrower cannot
        // check anything out.
        CreateBorrower(Borrower, 'BOR004', 'Karan Verma', 'karan.verma@example.com', 'Sales', true);
    end;

    local procedure CreateBorrower(var Borrower: Record "Lending Borrower"; BorrowerNo: Code[20]; Name: Text[100]; Email: Text[80]; Department: Text[50]; Blocked: Boolean)
    begin
        if Borrower.Get(BorrowerNo) then
            exit;

        Borrower.Init();
        Borrower."No." := BorrowerNo;
        Borrower.Name := Name;
        Borrower."E-Mail" := Email;
        Borrower.Department := Department;
        Borrower.Blocked := Blocked;
        Borrower.Insert(true);
    end;

    local procedure CreateLoans()
    var
        TodayDate: Date;
    begin
        TodayDate := Today();

        // 1) Active loan, not yet due.
        CreateDemoLoan('BOOK001', 'BOR001', TodayDate - 5, "Lending Loan Status"::Active);

        // 2) Loan that is now overdue (checked out 20 days ago, default
        //    14-day period, so the due date is 6 days in the past).
        CreateDemoLoan('BOOK002', 'BOR002', TodayDate - 20, "Lending Loan Status"::Overdue);

        // 3) Loan that has been returned.
        CreateDemoLoan('EQP001', 'BOR003', TodayDate - 10, "Lending Loan Status"::Returned);

        // 4) Loan for an item that was lost.
        CreateDemoLoan('EQP002', 'BOR001', TodayDate - 30, "Lending Loan Status"::Lost);

        // 5) A second, currently-active loan.
        CreateDemoLoan('ELEC001', 'BOR002', TodayDate - 2, "Lending Loan Status"::Active);

        // FURN001 is deliberately left with no loan, so a plain "fully
        // available, never borrowed" item is also represented.
    end;

    local procedure CreateDemoLoan(ItemNo: Code[20]; BorrowerNo: Code[20]; LoanDate: Date; FinalStatus: Enum "Lending Loan Status")
    var
        Loan: Record "Lending Loan";
        LendingMgt: Codeunit "Lending Management";
    begin
        // In this demo data set, each item is used in at most one loan, so
        // "does a loan for this item already exist" is a safe, simple
        // natural-key check - it means this specific demo scenario has
        // already been created (possibly by an earlier, partially-completed
        // run), so skip it instead of inserting a duplicate / colliding with
        // a leftover Entry No.
        Loan.SetRange("Item No.", ItemNo);
        if not Loan.IsEmpty() then
            exit;

        LendingMgt.CheckOut(ItemNo, BorrowerNo, LoanDate, Loan);

        case FinalStatus of
            "Lending Loan Status"::Overdue:
                LendingMgt.MarkOverdue(Loan);
            "Lending Loan Status"::Returned:
                LendingMgt.ReturnItem(Loan);
            "Lending Loan Status"::Lost:
                LendingMgt.MarkLost(Loan);
        end;
    end;

    var
        InstallSucceededMsg: Label 'Demo data installation completed successfully. Items, borrowers, and loans (Active, Overdue, Returned, and Lost) were installed together.';
        InstallFailedErr: Label 'Demo data installation failed, so nothing was saved (all demo data is installed as a single all-or-nothing operation). Underlying error: %1', Comment = '%1 = the error that caused the install to stop';
}
