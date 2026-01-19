unit DllQuatroProyectosClase;

interface

uses
  DmDatos, XMLDoc, XMLDom,System.SysUtils;

    procedure INICIAR(Empresa: PAnsiChar); stdcall;
    procedure FINALIZAR; stdcall;
    procedure TRASGENERARFACTURAE(IdFac: Double; XMLDocument: variant; var XMLText: AnsiString;
     var TextModified: boolean); stdcall;

Var
  Bd: TdmdDatos;

implementation

procedure INICIAR(Empresa: PAnsiChar); stdcall;
begin
  Bd := TdmdDatos.Create(nil);
  Bd.Conecta(Empresa);
end;

procedure FINALIZAR; stdcall;
begin
  bd.Free;
end;

procedure TRASGENERARFACTURAE(IdFac: Double; XMLDocument: variant; var XMLText: AnsiString;
     var TextModified: boolean); stdcall;
var
  XmlDoc: TXMLDocument;
  Interfaz:IInterface;
  DOMDocum: IDOMDocument;
  ANode, BNode, CNode, DNode, ENode, FNode, XNode : IDomNode;
  CodCLi : string;
  li, lj:integer;
  VALOR:STRING;
  lINFOR_REFERRECEP:string;
  InvoiceIssueNode, RefNode, NewNode, TextNode: IDOMNode;
  Nodes: IDOMNodeList;
  HasReceiverTransactionReference, HasFileReference: Boolean;
  InsertPos: Integer;
  i: Integer;
begin
  XmlDoc:=TXMLDocument.Create(nil);
  Interfaz:=XMLDocument;
  Supports(Interfaz,IDOMDocument,DOMDocum);
  XmlDoc.DOMDocument:=DOMDocum;

  bd.BuscarDatosLecturas(IdFac);
  //Si la factura tiene periodo de facturación.
    if ((bd.query.FieldByName('Qua_desde').AsString <> '') and (bd.query.FieldByName('qua_hasta').AsString <> '')) then
    begin

            //Aqui insertamos el preiodo de facturación

            with  XMLDoc do
            begin

               ANode := DOMDocument.getElementsByTagName('InvoiceIssueData')[0]; //Buscamos el nodo padre

               BNode := DOMDocument.createElement('InvoicingPeriod'); //Creamos el nuevo nodo
               ANode.insertBefore(BNode,ANode.childNodes.item[1]); //Le indicamos antes de que nodo hijo insertarlo

               CNode := DOMDocument.createElement('StartDate'); //Creamos el primer hijo
               BNode.appendChild(CNode);                     //Insertamos el primer hijo
               DNode := DOMDocument.createTextNode(formatdateTime('YYYY-MM-DD',bd.query.FieldByName('qua_desde').AsDateTime)); //Creamos el nodo para el valor
               CNode.appendChild(DNode); //Lo insertamos

               ENode := DOMDocument.createElement('EndDate');
               BNode.appendChild(ENode);
               FNode := DOMDocument.createTextNode(formatdateTime('YYYY-MM-DD',bd.query.FieldByName('qua_hasta').AsDateTime));

               ENode.appendChild(FNode);



            end;
    end;


    //.......
    XMLDocument := XmlDoc.DOMDocument;
    XmlDoc.Free;


end;

end.
