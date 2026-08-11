table 50211 "Lending Item"
{
    Caption = 'Lending Item';
    DataClassification = CustomerContent;
    LookupPageId = "Lending Item List";
    DrillDownPageId = "Lending Item List";

    fields
    {
        field(1; "No."; Code[20])
        {
            Caption = 'No.';
            DataClassification = CustomerContent;
        }
        field(2; Description; Text[100])
        {
            Caption = 'Description';
            DataClassification = CustomerContent;
        }
        field(3; Category; Enum "Lending Item Category")
        {
            Caption = 'Category';
            DataClassification = CustomerContent;
        }
        field(4; "Total Quantity"; Integer)
        {
            Caption = 'Total Quantity';
            DataClassification = CustomerContent;
            MinValue = 0;

            trigger OnValidate()
            begin
                if "Total Quantity" < 0 then
                    Error(NegativeQtyErr);
                // Keep Available Quantity in sync when Total Quantity is
                // adjusted directly (e.g. adding more copies to the shelf).
                "Available Quantity" += ("Total Quantity" - xRec."Total Quantity");
                if "Available Quantity" < 0 then
                    "Available Quantity" := 0;
            end;
        }
        field(5; "Available Quantity"; Integer)
        {
            Caption = 'Available Quantity';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(6; Blocked; Boolean)
        {
            Caption = 'Blocked';
            DataClassification = CustomerContent;
        }
    }

    keys
    {
        key(PK; "No.")
        {
            Clustered = true;
        }
    }

    var
        NegativeQtyErr: Label 'Total Quantity cannot be negative.';
}
