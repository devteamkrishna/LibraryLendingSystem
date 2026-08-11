codeunit 50221 "Lending Install"
{
    Subtype = Install;

    trigger OnInstallAppPerCompany()
    var
        Setup: Record "Lending Setup";
    begin
        Setup.GetSetup();
    end;
}
