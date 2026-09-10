unit UFormDemo;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.ExtDlgs,
  FluiEdit4D, Vcl.Imaging.pngimage;

type
  TFormDemo = class(TForm)
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    FluiEditPREVIEW: TFluiEdit4D;
    ScrollBox1: TScrollBox;
    gbBasic: TGroupBox;
    Label1: TLabel;
    lbTitleRounding: TLabel;
    LabelStyle: TLabel;
    cbBgColor: TColorBox;
    tbarRounding: TTrackBar;
    cbbStyle: TComboBox;
    gbBorder: TGroupBox;
    Label3: TLabel;
    LabelFocus: TLabel;
    cbBorderColor: TColorBox;
    cbFocusedColor: TColorBox;
    gbLabel: TGroupBox;
    Label4: TLabel;
    edtLabelCaption: TEdit;
    lbLabelSpacing: TLabel;
    tbarLabelSpacing: TTrackBar;
    gbHelper: TGroupBox;
    chkHelperVisible: TCheckBox;
    edtHelperText: TEdit;
    LabelHelperAlign: TLabel;
    cbbHelperAlign: TComboBox;
    gbMask: TGroupBox;
    Label7: TLabel;
    cbbMaskType: TComboBox;
    Label8: TLabel;
    edtTextHint: TEdit;
    gbIcon: TGroupBox;
    chkIconVisible: TCheckBox;
    Label6: TLabel;
    cbbIconPosition: TComboBox;
    LabelScale: TLabel;
    cbbIconScale: TComboBox;
    btnLoadIcon: TButton;
    OpenPictureDialog1: TOpenPictureDialog;
    imgFlui: TImage;

    procedure FormCreate(Sender: TObject);
    procedure ColorConfigChange(Sender: TObject);
    procedure tbarRoundingChange(Sender: TObject);
    procedure cbbStyleChange(Sender: TObject);
    procedure edtLabelCaptionChange(Sender: TObject);
    procedure tbarLabelSpacingChange(Sender: TObject);
    procedure HelperTextChange(Sender: TObject);
    procedure MaskConfigChange(Sender: TObject);
    procedure IconConfigChange(Sender: TObject);
    procedure btnLoadIconClick(Sender: TObject);
  private
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  // Basic Setup
  cbBgColor.Selected := FluiEditPREVIEW.BackgroundColor;
  tbarRounding.Position := FluiEditPREVIEW.Rounding;
  cbbStyle.ItemIndex := Integer(FluiEditPREVIEW.Style);

  // Colors
  cbBorderColor.Selected := FluiEditPREVIEW.BorderColor;
  cbFocusedColor.Selected := FluiEditPREVIEW.FocusedColor;

  // Label
  edtLabelCaption.Text := FluiEditPREVIEW.LabelCaption;
  tbarLabelSpacing.Position := FluiEditPREVIEW.LabelSpacing;

  // Helper Text
  chkHelperVisible.Checked := FluiEditPREVIEW.EnabledHelperText;
  edtHelperText.Text := FluiEditPREVIEW.HelperText;
  cbbHelperAlign.ItemIndex := Integer(FluiEditPREVIEW.HelperTextAlignment);

  // Mask & Hint
  cbbMaskType.ItemIndex := Integer(FluiEditPREVIEW.MaskType);
  edtTextHint.Text := FluiEditPREVIEW.TextHint;

  // Icon
  chkIconVisible.Checked := FluiEditPREVIEW.InnerIcon.Visible;
  cbbIconPosition.ItemIndex := Integer(FluiEditPREVIEW.InnerIcon.Position);
  cbbIconScale.ItemIndex := Integer(FluiEditPREVIEW.InnerIcon.ScaleMode);
end;

procedure TFormDemo.ColorConfigChange(Sender: TObject);
begin
  FluiEditPREVIEW.BackgroundColor := cbBgColor.Selected;
  FluiEditPREVIEW.BorderColor := cbBorderColor.Selected;
  FluiEditPREVIEW.FocusedColor := cbFocusedColor.Selected;
end;

procedure TFormDemo.tbarRoundingChange(Sender: TObject);
begin
  lbTitleRounding.Caption := 'Rounding: ' + tbarRounding.Position.ToString;
  FluiEditPREVIEW.Rounding := tbarRounding.Position;
end;

procedure TFormDemo.cbbStyleChange(Sender: TObject);
begin
  FluiEditPREVIEW.Style := TFluiEditStyle(cbbStyle.ItemIndex);
end;

procedure TFormDemo.edtLabelCaptionChange(Sender: TObject);
begin
  FluiEditPREVIEW.LabelCaption := edtLabelCaption.Text;
end;

procedure TFormDemo.tbarLabelSpacingChange(Sender: TObject);
begin
  lbLabelSpacing.Caption := 'Spacing: ' + tbarLabelSpacing.Position.ToString;
  FluiEditPREVIEW.LabelSpacing := tbarLabelSpacing.Position;
end;

procedure TFormDemo.HelperTextChange(Sender: TObject);
begin
  FluiEditPREVIEW.EnabledHelperText := chkHelperVisible.Checked;
  FluiEditPREVIEW.HelperText := edtHelperText.Text;
  FluiEditPREVIEW.HelperTextAlignment := TFluiHelperTextAlignment(cbbHelperAlign.ItemIndex);

  edtHelperText.Enabled := chkHelperVisible.Checked;
  cbbHelperAlign.Enabled := chkHelperVisible.Checked;
end;

procedure TFormDemo.MaskConfigChange(Sender: TObject);
begin
  FluiEditPREVIEW.MaskType := TFluiMaskType(cbbMaskType.ItemIndex);
  FluiEditPREVIEW.TextHint := edtTextHint.Text;
end;

procedure TFormDemo.IconConfigChange(Sender: TObject);
begin
  FluiEditPREVIEW.InnerIcon.Visible := chkIconVisible.Checked;
  FluiEditPREVIEW.InnerIcon.Position := TFluiInnerIconPosition(cbbIconPosition.ItemIndex);
  FluiEditPREVIEW.InnerIcon.ScaleMode := TFluiInnerIconScaleMode(cbbIconScale.ItemIndex);
end;

procedure TFormDemo.btnLoadIconClick(Sender: TObject);
begin
  if OpenPictureDialog1.Execute then
  begin
    FluiEditPREVIEW.InnerIcon.Picture.LoadFromFile(OpenPictureDialog1.FileName);
    chkIconVisible.Checked := True;
    IconConfigChange(nil);
  end;
end;

end.
