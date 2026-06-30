page 50102 "Sharepoint Doc. Upload Card"
{
    PageType = Card;
    SourceTable = "Sharepoint Doc. Upload Setup";
    ApplicationArea = All;
    Caption = 'Sharepoint Doc. Upload Setup';

    layout
    {
        area(content)
        {
            group(Group)
            {
                field("App Name"; Rec."App Name") { ApplicationArea = All; }
                field("Tenant Id"; Rec."Tenant Id") { ApplicationArea = All; }
                field("Client Id"; Rec."Client Id") { ApplicationArea = All; }
                field("Client Secret"; Rec."Client Secret") { ApplicationArea = All; }
                field("Power Automate URL"; Rec."Power Automate URL") { ApplicationArea = All; }
            }
        }
    }

    // Do not add actions that make this page discoverable from the list.
}
