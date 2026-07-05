program Sebi_Puzzle;

uses
  Forms,
  Main_Frm in 'Main_Frm.pas' {Main_Form},
  Setting_Frm in 'Setting_Frm.pas' {Setting_Form};

{$R *.RES}

begin
  Application.Initialize;
  Application.Title := 'Tile Puzzle';
  Application.CreateForm(TMain_Form, Main_Form);
  Application.Run;
end.
