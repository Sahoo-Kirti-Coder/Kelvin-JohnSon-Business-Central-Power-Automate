codeunit 50101 "Posted Invoice SharePoint Mgt"
{
    procedure SendInvDocToSharepoint(SalesInvHeader: Record "Sales Invoice Header")
    var
        TempBlob: Codeunit "Temp Blob";
        OutStr: OutStream;
        InStr: InStream;
        Base64Convert: Codeunit "Base64 Convert";
        PdfBase64: Text;
        RequestPageXml: Text;
        Json: Text;
        Client: HttpClient;
        Content: HttpContent;
        Response: HttpResponseMessage;
        Url: Text;
        Headers: HttpHeaders;
        BearerToken: Text;
        recAppRegistration: Record "Sharepoint Doc. Upload Setup";
    begin
        if recAppRegistration.Get('Business Central Power Automate') and (recAppRegistration."Tenant Id" <> '') and (recAppRegistration."Client Id" <> '') and (recAppRegistration."Client Secret" <> '') then
            Url := recAppRegistration."Power Automate URL"
        else
            exit;

        BearerToken := GetBearerToken();

        RequestPageXml :=
'<?xml version="1.0" standalone="yes"?>' +
'<ReportParameters name="Standard Sales - Invoice" id="1306">' +
'<Options>' +
'<Field name="LogInteraction">false</Field>' +
'<Field name="DisplayAssemblyInformation">false</Field>' +
'<Field name="DisplayShipmentInformation">false</Field>' +
'<Field name="DisplayAdditionalFeeNote">false</Field>' +
'<Field name="HideLinesWithZeroQuantity">false</Field>' +
'</Options>' +
'<DataItems>' +
'<DataItem name="Header">VERSION(1) SORTING(Field3) WHERE(Field3=1(%1))</DataItem>' +
'<DataItem name="Line">VERSION(1) SORTING(Field3,Field4)</DataItem>' +
'<DataItem name="ShipmentLine">VERSION(1) SORTING(Field1,Field2,Field3)</DataItem>' +
'<DataItem name="AssemblyLine">VERSION(1) SORTING(Field2,Field3)</DataItem>' +
'<DataItem name="WorkDescriptionLines">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="VATAmountLine">VERSION(1) SORTING(Field5,Field9,Field10,Field13,Field16)</DataItem>' +
'<DataItem name="VATClauseLine">VERSION(1) SORTING(Field5,Field9,Field10,Field13,Field16)</DataItem>' +
'<DataItem name="ReportTotalsLine">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="USReportTotalsLine">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="LineFee">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="PaymentReportingArgument">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="LeftHeader">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="RightHeader">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="LetterText">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="Totals">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="ContractBillingDetailsMapping">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="ContractBillingDetailsGrouping">VERSION(1) SORTING(Field1)</DataItem>' +
'<DataItem name="ContractBillingDetails">VERSION(1) SORTING(Field1)</DataItem>' +
'</DataItems>' +
'</ReportParameters>';

        RequestPageXml := StrSubstNo(RequestPageXml, SalesInvHeader."No.");

        TempBlob.CreateOutStream(OutStr);

        Report.SaveAs(
            Report::"Standard Sales - Invoice",
            RequestPageXml,
            ReportFormat::Pdf,
            OutStr);

        TempBlob.CreateInStream(InStr);

        PdfBase64 := Base64Convert.ToBase64(InStr);

        Json :=
        '{' +
        '"InvoiceNo":"' + SalesInvHeader."No." + '",' +
        '"FileName":"' + SalesInvHeader."No." + '.pdf",' +
        '"PdfBase64":"' + PdfBase64 + '"' +
        '}';

        Content.WriteFrom(Json);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/json');

        Client.DefaultRequestHeaders().Add('Authorization', 'Bearer ' + BearerToken);

        Client.Post(Url, Content, Response);

        if not Response.IsSuccessStatusCode() then begin
            Response.Content.ReadAs(Json);
            Error('Flow failed. Response: %1', Json);
        end else begin
            Message('Successfully sent the document to SharePoint');
        end;
    end;

    local procedure GetBearerToken(): Text
    var
        Client: HttpClient;
        Content: HttpContent;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        TokenUrl: Text;
        RequestBody: Text;
        ResponseText: Text;
        JsonResponse: JsonObject;
        JsonToken: JsonToken;
        TenantId: Text;
        ClientId: Text;
        ClientSecretValue: Text;
        recAppRegistration: Record "Sharepoint Doc. Upload Setup";
    begin
        if recAppRegistration.Get('Business Central Power Automate') and (recAppRegistration."Tenant Id" <> '') and (recAppRegistration."Client Id" <> '') and (recAppRegistration."Client Secret" <> '') then begin
            TenantId := recAppRegistration."Tenant Id";
            ClientId := recAppRegistration."Client Id";
            ClientSecretValue := recAppRegistration."Client Secret";
        end else
            exit('');

        TokenUrl := 'https://login.microsoftonline.com/' + TenantId + '/oauth2/v2.0/token';
        RequestBody :=
            'grant_type=client_credentials' +
            '&client_id=' + ClientId +
            '&client_secret=' + ClientSecretValue +
            '&scope=https%3A%2F%2Fservice.flow.microsoft.com%2F%2f.default';
        ;

        Content.WriteFrom(RequestBody);
        Content.GetHeaders(Headers);
        Headers.Clear();
        Headers.Add('Content-Type', 'application/x-www-form-urlencoded');

        Client.Post(TokenUrl, Content, Response);

        if not Response.IsSuccessStatusCode() then begin
            Response.Content.ReadAs(ResponseText);
            Error('Bearer token acquisition failed. Response: %1', ResponseText);
        end;

        Response.Content.ReadAs(ResponseText);

        JsonResponse.ReadFrom(ResponseText);
        JsonResponse.Get('access_token', JsonToken);
        exit(JsonToken.AsValue().AsText());
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Sales-Post", OnAfterPostSalesDoc, '', false, false)]
    procedure UpdateDocumentInSharepoint(SalesInvHdrNo: Code[20])
    var
        recSalesInvHeader: Record "Sales Invoice Header";
    begin
        if recSalesInvHeader.Get(SalesInvHdrNo) then
            SendInvDocToSharepoint(recSalesInvHeader);
    end;
}