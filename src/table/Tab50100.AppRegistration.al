table 50100 "Sharepoint Doc. Upload Setup"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "App Name"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Tenant Id"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Client Id"; Text[100])
        {
            DataClassification = ToBeClassified;
        }
        field(4; "Client Secret"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(5; "Power Automate URL"; Text[2048])
        {
            DataClassification = ToBeClassified;
        }
    }

    keys
    {
        key(Key1; "App Name")
        {
        }
    }
}
