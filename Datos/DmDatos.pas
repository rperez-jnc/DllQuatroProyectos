unit DmDatos;

interface

uses
  System.SysUtils, System.Classes, DLL_dmEstandar, Data.DB, Data.Win.ADODB;

type
  TdmdDatos = class(TdmDLL)
  private
    { Private declarations }
  public
    { Public declarations }
     procedure BuscarDatosLecturas(IdFact:double);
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

end.
