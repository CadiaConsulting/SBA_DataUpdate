pageextension 59101 "INT REINF Virtual Dir" extends "CADBR REINF Virtual Dir"
{
    Editable = true;
    ModifyAllowed = true;
    DeleteAllowed = true;

    actions
    {
        addfirst(Processing)
        {
            action(ExportFiles)
            {
                Caption = 'Export Reinf File';
                Promoted = true;
                ApplicationArea = Basic, Suite;
                Image = ViewOrder;
                ToolTip = 'Export Reinf File';

                trigger OnAction()
                var
                    REINFVirtualDir: Record "CADBR REINF Virtual Dir";
                    TempBlob: Codeunit "Temp Blob";
                    CRLF: Text[2];
                    InStr: InStream;
                    OutStr: OutStream;
                    varWriteText: Text;
                    FileName: Text;
                    ret: Text;
                    DateFilterStart: DateTime;
                    DateFilterEnd: DateTime;
                begin
                    DateFilterStart := CreateDateTime(20251213D, 000000T);
                    DateFilterEnd := CreateDateTime(20251214D, 235900T);

                    CRLF[1] := 13;
                    CRLF[2] := 10;

                    FileName := 'REINF' + format(Today) + '.txt';
                    //Inicia arquivo
                    TempBlob.CreateOutStream(OutStr, TextEncoding::Windows);

                    REINFVirtualDir.Reset();
                    REINFVirtualDir.SetRange("Date Modified", DateFilterStart, DateFilterEnd);
                    REINFVirtualDir.FindSet();
                    repeat
                        REINFVirtualDir.Calcfields(XML);

                        clear(ret);
                        //Busca as Linhas sem parentes
                        varWriteText := REINFVirtualDir."REINF Type" + '|';
                        varWriteText += REINFVirtualDir."REINF Process No." + '|';
                        varWriteText += REINFVirtualDir.Filename + '|';
                        varWriteText += format(REINFVirtualDir."Date Modified") + '|';

                        if REINFVirtualDir.XML.HasValue() then begin
                            REINFVirtualDir.XML.CreateInStream(InStr);
                            InStr.Read(ret);
                        end;
                        varWriteText += ret;
                        varWriteText += CRLF;
                        OutStr.WriteText(varWriteText);

                    until REINFVirtualDir.Next() = 0;

                    //Fecha Arquivo
                    TempBlob.CreateInStream(InStr, TextEncoding::Windows);
                    DownloadFromStream(InStr, '', '', '', FileName);
                end;
            }
            action(ImportFiles)
            {
                Caption = 'Import Reinf File';
                Promoted = true;
                ApplicationArea = Basic, Suite;
                Image = ImportCodes;
                ToolTip = 'Import Reinf File';

                trigger OnAction()
                var
                    REINFVirtualDir: Record "CADBR REINF Virtual Dir";
                    TempBlob: Codeunit "Temp Blob";
                    InStr: InStream;
                    OutStr: OutStream;
                    ret: Text;
                    DateFilter: DateTime;
                    PathToFile: Text;
                    Text003: label 'Send file...';
                    Text004: label 'All files (*.*)|*.*';
                    line: Text;
                    line2: Text;
                    REINFType: Text;
                    DateModifiedtxt: Text;
                    DateModified: Text;
                    TimeModified: Text;
                    VDate: Date;
                    VTime: time;
                    vDateTime: DateTime;
                begin

                    UploadIntoStream(Text003, '', Text004, PathToFile, InStr); //aqui
                    If PathToFile = '' Then
                        Exit;

                    while not (InStr.eos) do begin
                        InStr.ReadText(line);

                        REINFVirtualDir.Init();
                        REINFType := CopyStr(line, 1, StrPos(line, '|') - 1);
                        line2 := CopyStr(line, StrPos(line, '|') + 1, Strlen(line));
                        // REINFVirtualDir."REINF Type" + '|';
                        REINFVirtualDir."REINF Type" := REINFType;
                        REINFVirtualDir."REINF Process No." := CopyStr(line2, 1, StrPos(line2, '|') - 1);
                        line2 := CopyStr(line2, StrPos(line2, '|') + 1, Strlen(line2));

                        REINFVirtualDir.Filename := CopyStr(line2, 1, StrPos(line2, '|') - 1);
                        line2 := CopyStr(line2, StrPos(line2, '|') + 1, Strlen(line2));

                        DateModifiedtxt := CopyStr(line2, 1, StrPos(line2, '|') - 1);
                        line2 := CopyStr(line2, StrPos(line2, '|') + 1, Strlen(line2));

                        //DateModified := CopyStr(DateModified, 7, 8) + CopyStr(DateModified, 5, 2) + CopyStr(DateModified, 1, 4);
                        DateModified := CopyStr(DateModifiedtxt, 1, 8);
                        TimeModified := CopyStr(DateModifiedtxt, 10, 5);

                        Evaluate(VDate, DateModified);
                        Evaluate(VTime, TimeModified);
                        REINFVirtualDir."Date Modified" := CreateDateTime(VDate, VTime);

                        line2 := CopyStr(line2, StrPos(line2, '|') + 1, Strlen(line2));

                        REINFVirtualDir.XML.CreateOutStream(OutStr);
                        OutStr.Write(line2);

                        REINFVirtualDir.Insert();

                    end;

                end;
            }
        }

    }
}
