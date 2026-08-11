table 50210 "Lending Setup"
{
    Caption = 'Lending Setup';
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Primary Key"; Code[10])
        {
            Caption = 'Primary Key';
            DataClassification = CustomerContent;
        }
        field(2; "Default Loan Period (Days)"; Integer)
        {
            Caption = 'Default Loan Period (Days)';
            DataClassification = CustomerContent;
            MinValue = 1;
        }
        field(3; "Overdue Grace Days"; Integer)
        {
            Caption = 'Overdue Grace Days';
            DataClassification = CustomerContent;
            MinValue = 0;
        }
    }

    keys
    {
        key(PK; "Primary Key")
        {
            Clustered = true;
        }
    }

    procedure GetSetup()
    begin
        if not Get() then begin
            Init();
            "Primary Key" := '';
            "Default Loan Period (Days)" := 14;
            "Overdue Grace Days" := 2;
            Insert(true);
        end;
    end;
}
