pageextension 50100 PostedSalesInvoiceExt extends "Posted Sales Invoice"
{
    actions
    {
        addlast(Processing)
        {
            action(SendToSharePoint)
            {
                Caption = 'Send to SharePoint';
                ApplicationArea = All;
                Image = SendTo;

                trigger OnAction()
                var
                    Mgt: Codeunit "Posted Invoice SharePoint Mgt";
                begin
                    Mgt.SendInvDocToSharepoint(Rec);
                end;
            }
        }
    }
}