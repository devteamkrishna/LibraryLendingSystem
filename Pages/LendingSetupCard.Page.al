page 50230 "Lending Setup"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Lending Setup";
    InsertAllowed = false;
    DeleteAllowed = false;

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Default Loan Period (Days)"; Rec."Default Loan Period (Days)")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many days a loan runs by default before it is due.';
                }
                field("Overdue Grace Days"; Rec."Overdue Grace Days")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies how many days past the due date are allowed before a loan is treated as overdue.';
                }
            }
        }
    }

    actions
    {
        area(Processing)
        {
            action(InstallDemoData)
            {
                ApplicationArea = All;
                Caption = 'Install Demo Data';
                Image = DataEntry;
                ToolTip = 'Populates the app with sample items, borrowers, and loans so you can see every status and workflow in action.';

                trigger OnAction()
                var
                    DemoDataInstaller: Codeunit "Lending Demo Data Installer";
                begin
                    DemoDataInstaller.InstallDemoData();
                end;
            }
        }
    }

    trigger OnOpenPage()
    begin
        Rec.GetSetup();
    end;
}
