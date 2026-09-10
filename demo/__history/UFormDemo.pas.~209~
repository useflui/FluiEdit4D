unit UFormDemo;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, Vcl.ExtCtrls, Vcl.ComCtrls,
  FluiPanel4D, Vcl.Imaging.pngimage;

type
  TFormDemo = class(TForm)
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    FluiPanelPREVIEW: TFluiPanel;
    ScrollBox1: TScrollBox;
    gbBasic: TGroupBox;
    Label1: TLabel;
    cbColor: TColorBox;
    lbTitleRounding: TLabel;
    tbarRounding: TTrackBar;
    Label2: TLabel;
    chkTL: TCheckBox;
    chkTR: TCheckBox;
    chkBL: TCheckBox;
    chkBR: TCheckBox;
    gbBorder: TGroupBox;
    Label3: TLabel;
    cbBorderColor: TColorBox;
    lbBorderWidth: TLabel;
    tbarBorderWidth: TTrackBar;
    gbGradient: TGroupBox;
    chkEnableGradient: TCheckBox;
    Label4: TLabel;
    cbGradStart: TColorBox;
    Label5: TLabel;
    cbGradEnd: TColorBox;
    Label6: TLabel;
    cbbGradDirection: TComboBox;
    gbShadows: TGroupBox;
    chkDropShadow: TCheckBox;
    chkInnerShadow: TCheckBox;
    LabelDSBlur: TLabel;
    LabelDSOffsetY: TLabel;
    LabelDSAlpha: TLabel;
    cbDropColor: TColorBox;
    tbarDropBlur: TTrackBar;
    tbarDropOffsetY: TTrackBar;
    tbarDropAlpha: TTrackBar;
    LabelISBlur: TLabel;
    LabelISOffsetY: TLabel;
    LabelISAlpha: TLabel;
    cbInnerColor: TColorBox;
    tbarInnerBlur: TTrackBar;
    tbarInnerOffsetY: TTrackBar;
    tbarInnerAlpha: TTrackBar;
    imgFlui: TImage;
    procedure FormCreate(Sender: TObject);
    procedure cbColorChange(Sender: TObject);
    procedure tbarRoundingChange(Sender: TObject);
    procedure CornerCheckClick(Sender: TObject);
    procedure cbBorderColorChange(Sender: TObject);
    procedure tbarBorderWidthChange(Sender: TObject);
    procedure chkEnableGradientClick(Sender: TObject);
    procedure GradientChange(Sender: TObject);
    procedure DropShadowChange(Sender: TObject);
    procedure InnerShadowChange(Sender: TObject);
  private
    procedure UpdateCorners;
    procedure UpdateShadowUI;
  public
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  // Sincroniza a UI Inicial com os valores Default do Componente no DFM
  cbColor.Selected := FluiPanelPREVIEW.Color;
  cbBorderColor.Selected := FluiPanelPREVIEW.BorderColor;
  tbarRounding.Position := FluiPanelPREVIEW.Rounding;
  tbarBorderWidth.Position := Round(FluiPanelPREVIEW.BorderWidth);

  // Gradient
  chkEnableGradient.Checked := FluiPanelPREVIEW.EnableGradient;
  cbGradStart.Selected := FluiPanelPREVIEW.GradientColorStart;
  cbGradEnd.Selected := FluiPanelPREVIEW.GradientColorEnd;
  cbbGradDirection.ItemIndex := Integer(FluiPanelPREVIEW.GradientDirection);

  // Drop Shadow
  chkDropShadow.Checked := FluiPanelPREVIEW.DropShadowEnabled;
  cbDropColor.Selected := FluiPanelPREVIEW.DropShadowColor;
  tbarDropBlur.Position := FluiPanelPREVIEW.DropShadowBlur;
  tbarDropOffsetY.Position := FluiPanelPREVIEW.DropShadowOffsetY;
  tbarDropAlpha.Position := FluiPanelPREVIEW.DropShadowAlpha;

  // Inner Shadow
  chkInnerShadow.Checked := FluiPanelPREVIEW.InnerShadowEnabled;
  cbInnerColor.Selected := FluiPanelPREVIEW.InnerShadowColor;
  tbarInnerBlur.Position := FluiPanelPREVIEW.InnerShadowBlur;
  tbarInnerOffsetY.Position := FluiPanelPREVIEW.InnerShadowOffsetY;
  tbarInnerAlpha.Position := FluiPanelPREVIEW.InnerShadowAlpha;

  UpdateShadowUI;
end;

procedure TFormDemo.tbarRoundingChange(Sender: TObject);
begin
  lbTitleRounding.Caption := 'Rounding: ' + tbarRounding.Position.ToString;
  FluiPanelPREVIEW.Rounding := tbarRounding.Position;
end;

procedure TFormDemo.tbarBorderWidthChange(Sender: TObject);
begin
  lbBorderWidth.Caption := 'Width: ' + tbarBorderWidth.Position.ToString;
  FluiPanelPREVIEW.BorderWidth := tbarBorderWidth.Position;
end;

procedure TFormDemo.cbColorChange(Sender: TObject);
begin
  FluiPanelPREVIEW.Color := cbColor.Selected;
end;

procedure TFormDemo.cbBorderColorChange(Sender: TObject);
begin
  FluiPanelPREVIEW.BorderColor := cbBorderColor.Selected;
end;

procedure TFormDemo.CornerCheckClick(Sender: TObject);
begin
  UpdateCorners;
end;

procedure TFormDemo.UpdateCorners;
var
  LCorners: TFluiCorners;
begin
  LCorners := [];
  if chkTL.Checked then Include(LCorners, cpTopLeft);
  if chkTR.Checked then Include(LCorners, cpTopRight);
  if chkBR.Checked then Include(LCorners, cpBottomRight);
  if chkBL.Checked then Include(LCorners, cpBottomLeft);

  FluiPanelPREVIEW.Corners := LCorners;
end;

procedure TFormDemo.chkEnableGradientClick(Sender: TObject);
begin
  FluiPanelPREVIEW.EnableGradient := chkEnableGradient.Checked;
  cbGradStart.Enabled := chkEnableGradient.Checked;
  cbGradEnd.Enabled := chkEnableGradient.Checked;
  cbbGradDirection.Enabled := chkEnableGradient.Checked;
end;

procedure TFormDemo.GradientChange(Sender: TObject);
begin
  FluiPanelPREVIEW.GradientColorStart := cbGradStart.Selected;
  FluiPanelPREVIEW.GradientColorEnd := cbGradEnd.Selected;
  FluiPanelPREVIEW.GradientDirection := TFluiGradientDirection(cbbGradDirection.ItemIndex);
end;

procedure TFormDemo.DropShadowChange(Sender: TObject);
begin
  FluiPanelPREVIEW.DropShadowEnabled := chkDropShadow.Checked;
  FluiPanelPREVIEW.DropShadowColor := cbDropColor.Selected;
  FluiPanelPREVIEW.DropShadowBlur := tbarDropBlur.Position;
  FluiPanelPREVIEW.DropShadowOffsetY := tbarDropOffsetY.Position;
  FluiPanelPREVIEW.DropShadowAlpha := tbarDropAlpha.Position;

  LabelDSBlur.Caption := 'Blur: ' + tbarDropBlur.Position.ToString;
  LabelDSOffsetY.Caption := 'Offset Y: ' + tbarDropOffsetY.Position.ToString;
  LabelDSAlpha.Caption := 'Alpha: ' + tbarDropAlpha.Position.ToString;

  UpdateShadowUI;
end;

procedure TFormDemo.InnerShadowChange(Sender: TObject);
begin
  FluiPanelPREVIEW.InnerShadowEnabled := chkInnerShadow.Checked;
  FluiPanelPREVIEW.InnerShadowColor := cbInnerColor.Selected;
  FluiPanelPREVIEW.InnerShadowBlur := tbarInnerBlur.Position;
  FluiPanelPREVIEW.InnerShadowOffsetY := tbarInnerOffsetY.Position;
  FluiPanelPREVIEW.InnerShadowAlpha := tbarInnerAlpha.Position;

  LabelISBlur.Caption := 'Blur: ' + tbarInnerBlur.Position.ToString;
  LabelISOffsetY.Caption := 'Offset Y: ' + tbarInnerOffsetY.Position.ToString;
  LabelISAlpha.Caption := 'Alpha: ' + tbarInnerAlpha.Position.ToString;

  UpdateShadowUI;
end;

procedure TFormDemo.UpdateShadowUI;
begin
  cbDropColor.Enabled := chkDropShadow.Checked;
  tbarDropBlur.Enabled := chkDropShadow.Checked;
  tbarDropOffsetY.Enabled := chkDropShadow.Checked;
  tbarDropAlpha.Enabled := chkDropShadow.Checked;

  cbInnerColor.Enabled := chkInnerShadow.Checked;
  tbarInnerBlur.Enabled := chkInnerShadow.Checked;
  tbarInnerOffsetY.Enabled := chkInnerShadow.Checked;
  tbarInnerAlpha.Enabled := chkInnerShadow.Checked;
end;

end.
