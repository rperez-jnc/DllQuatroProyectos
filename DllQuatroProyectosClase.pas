unit DllQuatroProyectosClase;

interface

uses
  DmDatos, XMLDoc, XMLDom,System.SysUtils,RowObject, Dialogs, System.UITypes, WinApi.activex, JncLib, Dll_modelo;

    procedure INICIAR(Empresa: PAnsiChar); stdcall;
    procedure FINALIZAR; stdcall;
    procedure TRASGENERARFACTURAE(IdFac: Double; XMLDocument: variant; var XMLText: AnsiString;
     var TextModified: boolean); stdcall;
    function ANTESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; var Cabecera: variant; var Lineas: variant;
    Estado: integer): boolean; stdcall;
     procedure DESPUESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; Estado: integer); stdcall;

Var
  Bd: TdmdDatos;


implementation

procedure INICIAR(Empresa: PAnsiChar); stdcall;
begin
  Bd := TdmdDatos.Create(nil);
  Bd.Conecta(Empresa);
  CoInitialize(nil);
  Bd.InicializaNax();
  Bd.Regrabado := False;
end;

procedure FINALIZAR; stdcall;
begin
  Bd.FinalizaNax;
  bd.Free;
  coUninitialize;
end;

procedure TRASGENERARFACTURAE(IdFac: Double; XMLDocument: variant; var XMLText: AnsiString;
     var TextModified: boolean); stdcall;
var
  XmlDoc: TXMLDocument;
  Interfaz: IInterface;
  DOMDocum: IDOMDocument;
  ANode, BNode, CNode, DNode, ENode, FNode: IDOMNode;
  InvoiceLines: IDOMNodeList;
  InvoiceLineNode: IDOMNode;
  AdditionalInfoNode: IDOMNode;
  ItemDescriptionNode: IDOMNode;
  QuantityNode: IDOMNode;
  ChildNode: IDOMNode;
  ClonedNode: IDOMNode;
  i, j: Integer;
begin
  XmlDoc := TXMLDocument.Create(nil);
  try
    Interfaz := XMLDocument;
    if not Supports(Interfaz, IDOMDocument, DOMDocum) then
      Exit;

    XmlDoc.DOMDocument := DOMDocum;

    bd.BuscarDatosLecturas(IdFac);

    // Si la factura tiene periodo de facturacion.
    if (bd.query.FieldByName('Qua_desde').AsString <> '') and
       (bd.query.FieldByName('qua_hasta').AsString <> '') then
    begin
      // Insertamos el periodo de facturacion.
      ANode := DOMDocum.getElementsByTagName('InvoiceIssueData')[0];

      if ANode <> nil then
      begin
        BNode := DOMDocum.createElement('InvoicingPeriod');
        ANode.insertBefore(BNode, ANode.childNodes.item[1]);

        CNode := DOMDocum.createElement('StartDate');
        BNode.appendChild(CNode);
        DNode := DOMDocum.createTextNode(
          FormatDateTime('yyyy-mm-dd', bd.query.FieldByName('Qua_desde').AsDateTime));
        CNode.appendChild(DNode);

        ENode := DOMDocum.createElement('EndDate');
        BNode.appendChild(ENode);
        FNode := DOMDocum.createTextNode(
          FormatDateTime('yyyy-mm-dd', bd.query.FieldByName('qua_hasta').AsDateTime));
        ENode.appendChild(FNode);
      end;
    end;

    // Para cada linea de factura, copiamos todo el contenido de
    // AdditionalLineItemInformation dentro de ItemDescription.
    InvoiceLines := DOMDocum.getElementsByTagName('InvoiceLine');

    for i := 0 to InvoiceLines.length - 1 do
    begin
      InvoiceLineNode := InvoiceLines.item[i];
      AdditionalInfoNode := nil;
      ItemDescriptionNode := nil;
      QuantityNode := nil;

      // Buscamos solamente entre los hijos directos de InvoiceLine para no
      // mezclar nodos pertenecientes a otras estructuras de la factura.
      for j := 0 to InvoiceLineNode.childNodes.length - 1 do
      begin
        ChildNode := InvoiceLineNode.childNodes.item[j];

        if SameText(ChildNode.nodeName, 'AdditionalLineItemInformation') then
          AdditionalInfoNode := ChildNode
        else if SameText(ChildNode.nodeName, 'ItemDescription') then
          ItemDescriptionNode := ChildNode
        else if SameText(ChildNode.nodeName, 'Quantity') then
          QuantityNode := ChildNode;
      end;

      // Si la linea no contiene AdditionalLineItemInformation, no se modifica.
      if AdditionalInfoNode = nil then
        Continue;

      // Normalmente ItemDescription ya existe. Si no existe, se crea en la
      // posicion correcta del esquema FacturaE: antes de Quantity.
      if ItemDescriptionNode = nil then
      begin
        ItemDescriptionNode := DOMDocum.createElement('ItemDescription');

        if QuantityNode <> nil then
          InvoiceLineNode.insertBefore(ItemDescriptionNode, QuantityNode)
        else
          InvoiceLineNode.appendChild(ItemDescriptionNode);
      end;

      // Eliminamos el contenido anterior de ItemDescription.
      while ItemDescriptionNode.childNodes.length > 0 do
        ItemDescriptionNode.removeChild(ItemDescriptionNode.childNodes.item[0]);

      // Clonamos todos los hijos para conservar texto, saltos de linea y
      // cualquier posible nodo CDATA sin realizar conversiones de codificacion.
      for j := 0 to AdditionalInfoNode.childNodes.length - 1 do
      begin
        ClonedNode := AdditionalInfoNode.childNodes.item[j].cloneNode(True);
        ItemDescriptionNode.appendChild(ClonedNode);
      end;
    end;

    XMLDocument := XmlDoc.DOMDocument;
  finally
    XmlDoc.Free;
  end;
end;

function ANTESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; var Cabecera: variant; var Lineas: variant;
    Estado: integer): boolean; stdcall;
var
  Dataset: TDatasetObject;
  lProValida : boolean;

begin
  result := true;
  if ((Documento = 'FC') and (Estado < 2)) then
  begin


      Dataset := TDatasetObject.Create(Cabecera);
       try
           lProValida := Bd.Hayquevalidarpago(Dataset.Rows[0].FieldByName('CodPro').Value);

           if lProValida then
           begin
             if ifnull(Dataset.Rows[0].FieldByName('QUA_VALIPAGO').Value ,'F') = 'F' then
                   Dataset.Rows[0].FieldByName('CONVENCIM').Value := 'F'
             else
                  Dataset.Rows[0].FieldByName('CONVENCIM').Value := 'T';

            DataSet.applyto(Cabecera);
           end;
       finally
          Dataset.free;

       end;
  end;
end;


procedure DESPUESDEGUARDARDOCUMENTOV2(Documento: AnsiString; IdDoc: Double; Estado: integer); stdcall;
var
 lValidaPago: boolean;
 lCodPro:string;
 lProValida:boolean;

begin
    if aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('FC')] = 'T' then
    BEGIN
         aGuardadoPorDll[TTablaA3.tipoDocumentoPorParam('FC')] := 'F';
         aGuardadoPorDllFactura := 'T';
    END
    ELSE
    BEGIN

      if ((Documento = 'FC') and (Estado < 2)) then
      begin
         lCodPro := bd.BuscarProveedor(IdDoc);
         lProValida := Bd.Hayquevalidarpago(lCodPro);
         if lProValida then
         begin
             if aGuardadoPorDllFactura = 'T' then
             begin
                aGuardadoPorDllFactura:= 'F';
                exit;
             end;
             if  Bd.Regrabado then
             begin
                 Bd.Regrabado := false;
                 exit;
             end;
             lValidaPago := Bd.BuscarValidaPago(IdDoc);
             if lValidaPago then
             begin

               Bd.RegrabarFactura(IdDoc);

             end;
         end;
      end;
    END;


end;
end.
