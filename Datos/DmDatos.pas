unit DmDatos;

interface

uses
  a3ERPActiveX_TLB,System.SysUtils, System.Classes, DLL_dmEstandar, Data.DB, Data.Win.ADODB, Dll_modelo,
  Dialogs, System.UITypes, JncLib;

type
  TdmdDatos = class(TdmDLL)
  private
    FRegrabado: boolean;
    { Private declarations }
  public
    { Public declarations }
     procedure FinalizaNax();
    procedure InicializaNax();

     procedure BuscarDatosLecturas(IdFact:double);
     function BuscarValidaPago(vIdFacc:double):boolean;
     procedure RegrabarFactura(vIdFacc:double);
     procedure ModificaFactura(vIdFacc:double);
     function Hayquevalidarpago(vCodPro:string):boolean;
     function BuscarProveedor(vIdFacc:double):string;

     property Regrabado : boolean read FRegrabado write FRegrabado;
  end;

var
  dmdDatos: TdmdDatos;

implementation

{%CLASSGROUP 'Vcl.Controls.TControl'}

{$R *.dfm}

{ TdmdDatos }

procedure TdmdDatos.BuscarDatosLecturas(IdFact: double);
begin
    with query do
    begin
          Close;
          Parameters.Clear;
          SQL.Clear;

          SQL.Add(' select Cabecera.qua_desde, Cabecera.qua_hasta ');
          SQL.Add(' from Cabefacv Cabecera with(nolock) ') ;
          SQL.Add(' where Cabecera.IdFacv = :PIdFact ');

          parameters.ParamByName('PIdFact').Value := IdFact;

          OPEN;

    end;
end;

function TdmdDatos.BuscarProveedor(vIdFacc: double): string;
begin
      with query do
    begin
          Close;
          Parameters.Clear;
          SQL.Clear;

          SQL.Add(' select CodPro ');
          SQL.Add(' from Cabefacc Cabecera with(nolock) ') ;
          SQL.Add(' where Cabecera.IdFacc = :PIdFact ');

          parameters.ParamByName('PIdFact').Value := vIdFacc;

          OPEN;

          result := fieldbyname('CodPro').AsString;

    end;
end;

function TdmdDatos.BuscarValidaPago(vIdFacc: double): boolean;
begin
     with query do
    begin
          Close;
          Parameters.Clear;
          SQL.Clear;

          SQL.Add(' select coalesce(Cabecera.qua_valipago,''F'') ValidaPago ');
          SQL.Add(' from Cabefacc Cabecera with(nolock) ') ;
          SQL.Add(' where Cabecera.IdFacc = :PIdFact ');

          parameters.ParamByName('PIdFact').Value := vIdFacc;

          OPEN;

          result := fieldbyname('ValidaPago').AsString = 'T';

    end;
end;

procedure TdmdDatos.FinalizaNax;
begin
   NaxEnlace := nil;
end;

function TdmdDatos.Hayquevalidarpago(vCodPro: string): boolean;
begin
     with query do
    begin
          Close;
          Parameters.Clear;
          SQL.Clear;

          SQL.Add(' select coalesce(qua_validar,''F'') ValidaPago ');
          SQL.Add(' from proveed  with(nolock) ') ;
          SQL.Add(' where codpro = :PCodPro ');

          parameters.ParamByName('PCodPro').Value := cuadrasiesnumerico(vCodPro,8);

          OPEN;

          result := fieldbyname('ValidaPago').AsString = 'T';

    end;
end;

procedure TdmdDatos.InicializaNax;
begin
  NaxEnlace := CoEnlace.Create;
  NaxEnlace.RaiseOnException := true;
  NaxEnlace.Iniciar('','');
end;

procedure TdmdDatos.ModificaFactura(vIdFacc: double);
var
  NaxFactura : Factura;
begin
 showmessage('ModificaFactura');
 NaxFactura := coFactura.Create;
 NaxFactura.Iniciar;
 NaxFactura.Modifica(vIdFacc, true);
 NaxFactura.AsStringCab['Referencia'] :=  NaxFactura.AsStringCab['Referencia']  + '.';
 aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('FC')] := 'T';
 NaxFactura.Anade;
 NaxFactura.Acabar;

end;

procedure TdmdDatos.RegrabarFactura(vIdFacc: double);
var
  NaxFactura : Factura;
begin

 NaxFactura := coFactura.Create;
 NaxFactura.Iniciar;
 NaxFactura.Modifica(vIdFacc, true);
 NaxFactura.AsStringCab['Referencia'] :=  NaxFactura.AsStringCab['Referencia']  + '.';
 aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('FC')] := 'T';
 Regrabado := true;

 NaxFactura.Anade;
 NaxFactura.Acabar;

end;

end.
