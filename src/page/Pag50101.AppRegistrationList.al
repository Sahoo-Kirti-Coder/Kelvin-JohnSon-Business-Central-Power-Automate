page 50101 "Sharepoint Doc. Upload List"
{
    PageType = List;
    SourceTable = "Sharepoint Doc. Upload Setup";
    ApplicationArea = All;
    Caption = 'Sharepoint Doc. Upload Setups';
    UsageCategory = Administration;
    CardPageId = 50102;
    Editable = false;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("App Name"; Rec."App Name")
                {
                }
                field("Tenant Id"; Rec."Tenant Id")
                {
                }
                field("Client Id"; Rec."Client Id")
                {
                }
            }
        }
    }

    actions
    {
        area(processing)
        {
            // No Edit action that opens the card page is added here.
            // If you want a custom view action, add it and control navigation explicitly.
        }
    }
}
