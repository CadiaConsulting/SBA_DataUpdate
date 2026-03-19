page 59100 Vat254Update
{
    ApplicationArea = All;
    Caption = 'Vat254Update';
    PageType = List;
    SourceTable = Vat254Update;
    UsageCategory = Lists;
    Permissions = tabledata "VAT Entry" = RIMD;

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ToolTip = 'Specifies the value of the Entry No. field.';
                }
                field("Document No."; Rec."Document No.")
                {
                    ToolTip = 'Specifies the value of the Document No. field.';
                }
            }
        }

    }
    actions
    {
        area(Processing)
        {
            action(ImportExcel)
            {
                ApplicationArea = All;
                Caption = 'Atualizar Dados';
                Image = CreateDocument;
                ToolTip = 'Atualizar Dados';

                trigger OnAction();
                var
                    VatEntry: Record "VAT Entry";
                    Vat254: Record Vat254Update;

                begin
                    Vat254.Reset();
                    if Vat254.FindSet() then
                        repeat
                            VatEntry.Reset();
                            VatEntry.SetRange("Document No.", Vat254."Document No.");
                            VatEntry.SetRange("CADBR Tax Identification", VatEntry."CADBR Tax Identification"::PCC);
                            if VatEntry.FindSet() then
                                repeat

                                    VatEntry."CADBR Payment/Receipt Base" := 0;
                                    VatEntry.Modify();

                                until VatEntry.Next() = 0;

                        until Vat254.Next() = 0;


                    CurrPage.SaveRecord();
                    CurrPage.Update();
                    Message('Update');
                end;
            }
        }
    }
}
