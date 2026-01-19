unit DatosIni;

interface

uses dll_fichIni, System.SysUtils, Dialogs, System.Classes, JncLib;

type
   //Clase encargada de leer los datos de un fichero ini.
  TDatosIniAplicacion = class(TDllDatosIni)
  private
//    FImporteRecargo: double;
//    FFamiliaRecargo: string;
//    FFamiliaRecargoList: TStringList;


   public
    procedure LeeIni; override;

//    property FamiliaRecargo: string read FFamiliaRecargo write FFamiliaRecargo;
//    property FamiliaRecargoList: TStringList read FFamiliaRecargoList write FFamiliaRecargoList;
//
//    property ImporteRecargo: double read FImporteRecargo write FImporteRecargo;

  end;

implementation

{ TDatosIniAplicacion }

procedure TDatosIniAplicacion.LeeIni;
//var
//  lImporteRecargo:string;
//  li:integer;
begin
  inherited;

//  FamiliaRecargo:= FArchivoIni.ReadString('Opciones', 'FamiliaRecargo', '');
//  FamiliaRecargoList := TStringList.Create;
//  FamiliaRecargoList.Delimiter := ',';
//  FamiliaRecargoList.DelimitedText := uppercase(FamiliaRecargo);
//
//
//  lImporteRecargo := FArchivoIni.ReadString('Opciones', 'ImporteRecargo', '0');
//  ImporteRecargo:= formateafloat(lImporteRecargo);
end;


end.
