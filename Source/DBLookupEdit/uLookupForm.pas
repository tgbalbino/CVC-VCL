unit uLookupForm;

interface

uses
  System.Classes, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.DBGrids, Data.DB, Vcl.Buttons, Vcl.Grids, System.Math, System.SysUtils;

type
  TfrmLookup = class(TForm)
    Panel1: TPanel;
    DBGrid1: TDBGrid;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    procedure btnOkClick(Sender: TObject);
    procedure btnCancelClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure DBGrid1DblClick(Sender: TObject);
    procedure DBGrid1KeyPress(Sender: TObject; var Key: Char);
  private
    FResult: Boolean;
    FDataSource: TDataSource;
    FHiddenFields: TStringList;
    FDisplayFields: TStringList;
    function SplitStr(const Str, Delimiter: string): TArray<string>;
    procedure HideGridColumns;
    procedure ApplyColumnCaptions(const ACaptionCampos: string);
    class function DefaultCaption(const AFieldName: string): string;
  public
    class function Execute(ADataSet: TDataSet; ACaptionCampos: string;
      HiddenFields: string = ''; DisplayFields: string = ''): Boolean;
  end;

implementation

{$R *.dfm}

procedure TfrmLookup.btnCancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TfrmLookup.btnOkClick(Sender: TObject);
begin
  FResult := true;
  ModalResult := mrOk;
end;

procedure TfrmLookup.DBGrid1DblClick(Sender: TObject);
begin
  btnOk.Click;
end;

procedure TfrmLookup.DBGrid1KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
    btnOk.Click;
end;

class function TfrmLookup.Execute(ADataSet: TDataSet; ACaptionCampos: string;
  HiddenFields: string = ''; DisplayFields: string = ''): Boolean;
var
  frm: TfrmLookup;
begin
  frm := TfrmLookup.Create(nil);
  try
    frm.FDataSource.DataSet := ADataSet;
    frm.DBGrid1.DataSource := frm.FDataSource;

    frm.FHiddenFields.DelimitedText := HiddenFields;
    frm.FDisplayFields.DelimitedText := DisplayFields;

    frm.HideGridColumns;
    frm.ApplyColumnCaptions(ACaptionCampos);
    frm.FResult := False;
    frm.ShowModal;
    Result := frm.FResult;
  finally
    frm.Free;
  end;
end;

procedure TfrmLookup.FormCreate(Sender: TObject);
begin
  FHiddenFields := TStringList.Create;
  FDisplayFields := TStringList.Create;
  FDataSource := TDataSource.Create(nil);
end;

procedure TfrmLookup.FormDestroy(Sender: TObject);
begin
  FHiddenFields.Free;
  FDisplayFields.Free;
  FDataSource.Free;
end;

procedure TfrmLookup.HideGridColumns;
var
  i: Integer;
  FieldName: string;
begin
  for i := 0 to DBGrid1.Columns.Count - 1 do
  begin
    FieldName := DBGrid1.Columns[i].Field.FieldName;
    if (FDisplayFields.Count > 0) then
      DBGrid1.Columns[i].Visible := FDisplayFields.IndexOf(FieldName) >= 0
    else if FHiddenFields.IndexOf(FieldName) >= 0 then
      DBGrid1.Columns[i].Visible := False
    else
      DBGrid1.Columns[i].Visible := True;
  end;
end;

// Titulo legivel para a coluna sem legenda em CaptionCampos, em vez do nome
// do campo no banco (IDMUNICIPIO, NOME_MUNICIPIO).
class function TfrmLookup.DefaultCaption(const AFieldName: string): string;
const
  Titulos: array[0..11, 0..1] of string = (
    ('NOME_MUNICIPIO', 'Munic'#237'pio'),
    ('DESCRICAO', 'Descri'#231#227'o'),
    ('REFERENCIA', 'Refer'#234'ncia'),
    ('CODIGO', 'C'#243'digo'),
    ('CPFCNPJ', 'CPF/CNPJ'),
    ('CODIGOBARRAS', 'C'#243'digo de barras'),
    ('CODIGO_BARRAS', 'C'#243'digo de barras'),
    ('STATUS', 'Situa'#231#227'o'),
    ('REVISAO', 'Revis'#227'o'),
    ('OUTROS', 'Outros'),
    ('IDUF', 'UF'),
    ('SIGLA', 'UF'));
var
  I: Integer;
  Nome: string;
begin
  Nome := UpperCase(AFieldName);
  for I := Low(Titulos) to High(Titulos) do
    if Nome = Titulos[I, 0] then
      Exit(Titulos[I, 1]);

  // Chaves (ID, IDPESSOA, IDMUNICIPIO...).
  if Copy(Nome, 1, 2) = 'ID' then
    Exit('C'#243'digo');

  Result := LowerCase(StringReplace(Nome, '_', ' ', [rfReplaceAll]));
  if Result <> '' then
    Result[1] := UpCase(Result[1]);
end;

procedure TfrmLookup.ApplyColumnCaptions(const ACaptionCampos: string);
var
  Colunas: TArray<string>;
  I, IndiceCaption: Integer;
  Titulo: string;
begin
  Colunas := SplitStr(ACaptionCampos, ',');
  IndiceCaption := 0;
  for I := 0 to DBGrid1.Columns.Count - 1 do
    if DBGrid1.Columns[I].Visible then
    begin
      Titulo := '';
      if IndiceCaption <= High(Colunas) then
        Titulo := Trim(Colunas[IndiceCaption]);
      if Titulo = '' then
        Titulo := DefaultCaption(DBGrid1.Columns[I].Field.FieldName);
      DBGrid1.Columns[I].Title.Caption := Titulo;
      Inc(IndiceCaption);
    end;
end;

function TfrmLookup.SplitStr(const Str, Delimiter: string): TArray<string>;
var
  S: string;
  P: Integer;
begin
  S := Str;
  SetLength(Result, 0);
  while S <> '' do
  begin
    P := Pos(Delimiter, S);
    if P > 0 then
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Trim(Copy(S, 1, P - 1));
      Delete(S, 1, P);
    end
    else
    begin
      SetLength(Result, Length(Result) + 1);
      Result[High(Result)] := Trim(S);
      S := '';
    end;
  end;
end;

end.
