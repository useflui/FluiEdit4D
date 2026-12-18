unit FluiEdit4D;

interface

uses
  System.SysUtils, System.Classes, System.Math, System.Types, System.UITypes,
  System.Character,
  Vcl.Controls, Vcl.StdCtrls, Vcl.Graphics, Vcl.ExtCtrls, Vcl.Forms, Vcl.Mask,
  Winapi.Windows, Winapi.Messages, Winapi.ActiveX, Winapi.GDIPOBJ, Winapi.GDIPAPI,
  Vcl.Imaging.pngimage, Vcl.Imaging.jpeg, Vcl.Imaging.GIFImg;

const
  WM_FLUI_MOTION_CONFIG = WM_USER + 751;

type
  TFluiEditStyle = (fsNormal, fsLabelOnTop, fsOutline);

  TFluiMaskType = (mtNone, mtCPF, mtCNPJ, mtDate, mtPhone, mtEmail, mtDecimal,
    mtCurrency, mtLetters, mtNumbers, mtCEP);

  TFluiEditValidationState = (vsNone, vsError, vsSuccess, vsWarning);

  TFluiHelperTextAlignment = (haLeft, haCenter, haRight);

  TFluiInnerIconScaleMode = (smOriginal, smStretch, smProportional);
  TFluiInnerIconPosition = (ipLeft, ipRight);

  TFluiInnerIcon = class(TPersistent)
  private
    FOwner: TPersistent;
    FPicture: TPicture;
    FPosition: TFluiInnerIconPosition;
    FSpacing: Integer;
    FScaleMode: TFluiInnerIconScaleMode;
    FVisible: Boolean;
    procedure SetPicture(const Value: TPicture);
    procedure SetPosition(const Value: TFluiInnerIconPosition);
    procedure SetSpacing(const Value: Integer);
    procedure SetScaleMode(const Value: TFluiInnerIconScaleMode);
    procedure SetVisible(const Value: Boolean);
    procedure Changed;
    procedure PictureChanged(Sender: TObject);
  protected
    function GetOwner: TPersistent; override;
  public
    constructor Create(AOwner: TPersistent);
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
  published
    property Picture: TPicture read FPicture write SetPicture;
    property Position: TFluiInnerIconPosition read FPosition write SetPosition
      default ipLeft;
    property Spacing: Integer read FSpacing write SetSpacing default 4;
    property ScaleMode: TFluiInnerIconScaleMode read FScaleMode
      write SetScaleMode default smProportional;
    property Visible: Boolean read FVisible write SetVisible default True;
  end;

  TFluiEditMotion = class(TPersistent)
  private
    FEnabled: Boolean;
    FBorderBeamOnFocus: Boolean;
    FBorderBeamColorStart: TColor;
    FBorderBeamColorEnd: TColor;
    FBorderBeamWidth: Single;
    FShakeOnError: Boolean;
    FOnChange: TNotifyEvent;
    procedure DoChanged;
    function IsBorderBeamWidthStored: Boolean;
    procedure SetEnabled(const Value: Boolean);
    procedure SetBorderBeamOnFocus(const Value: Boolean);
    procedure SetBorderBeamColorStart(const Value: TColor);
    procedure SetBorderBeamColorEnd(const Value: TColor);
    procedure SetBorderBeamWidth(const Value: Single);
    procedure SetShakeOnError(const Value: Boolean);
  public
    constructor Create;
    procedure Assign(Source: TPersistent); override;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  published
    property Enabled: Boolean read FEnabled write SetEnabled default True;
    property BorderBeamOnFocus: Boolean read FBorderBeamOnFocus write SetBorderBeamOnFocus default False;
    property BorderBeamColorStart: TColor read FBorderBeamColorStart write SetBorderBeamColorStart default $00EB6325;
    property BorderBeamColorEnd: TColor read FBorderBeamColorEnd write SetBorderBeamColorEnd default $00ED3A7C;
    property BorderBeamWidth: Single read FBorderBeamWidth write SetBorderBeamWidth stored IsBorderBeamWidthStored;
    property ShakeOnError: Boolean read FShakeOnError write SetShakeOnError default True;
  end;

  TFluiEdit4D = class(TCustomControl)
  private
    FEdit: TMaskEdit;
    FLabel: TLabel;
    FInnerIcon: TFluiInnerIcon;
    FRounding: Integer;
    FStyle: TFluiEditStyle;
    FBorderColor: TColor;
    FHoverBorderColor: TColor;
    FFocusedColor: TColor;
    FBackgroundColor: TColor;
    FDisabledColor: TColor;
    FBorderWidth: Single;
    FShowFocusRing: Boolean;
    FFocused: Boolean;
    FHovered: Boolean;
    FLabelSpacing: Integer;
    FLabelFont: TFont;
    FOnChange: TNotifyEvent;
    FTextHint: string;
    FTextHintOpacity: Byte;
    FOldEditProc: TWndMethod;
    FHelperLabel: TLabel;
    FHelperTextFont: TFont;
    FEnabledHelperText: Boolean;
    FHelperTextAlignment: TFluiHelperTextAlignment;
    FMaskType: TFluiMaskType;
    FFormatting: Boolean;

    // Validacao, Limpar, Senha e Contador
    FValidationState: TFluiEditValidationState;
    FErrorColor: TColor;
    FSuccessColor: TColor;
    FWarningColor: TColor;
    FShowClearButton: Boolean;
    FShowPasswordToggle: Boolean;
    FPasswordRevealed: Boolean;
    FStoredPasswordChar: Char;
    FShowCharCount: Boolean;
    FClearBtnRect: TRect;
    FPassBtnRect: TRect;
    FClearBtnHovered: Boolean;
    FPassBtnHovered: Boolean;

    // Motion & Micro-interacoes
    FMotion: TFluiEditMotion;
    FMotionTimer: TTimer;
    FBeamPhase: Single;
    FShakeActive: Boolean;
    FShakeStartTick: Cardinal;
    FShakeOffsetX: Single;

    procedure SetRounding(const Value: Integer);
    procedure SetStyle(const Value: TFluiEditStyle);
    procedure SetBorderColor(const Value: TColor);
    procedure SetHoverBorderColor(const Value: TColor);
    procedure SetFocusedColor(const Value: TColor);
    procedure SetBackgroundColor(const Value: TColor);
    procedure SetDisabledColor(const Value: TColor);
    procedure SetBorderWidth(const Value: Single);
    procedure SetShowFocusRing(const Value: Boolean);
    procedure SetText(const Value: string);
    function GetText: string;
    procedure SetPasswordChar(const Value: Char);
    function GetPasswordChar: Char;
    procedure SetLabelSpacing(const Value: Integer);
    procedure SetLabelCaption(const Value: string);
    function GetLabelCaption: string;
    procedure SetLabelFont(const Value: TFont);
    procedure SetReadOnly(const Value: Boolean);
    function GetReadOnly: Boolean;
    procedure SetMaxLength(const Value: Integer);
    function GetMaxLength: Integer;
    procedure SetTextHint(const Value: string);
    function GetTextHint: string;
    procedure SetTextHintOpacity(const Value: Byte);
    procedure SetInnerIcon(const Value: TFluiInnerIcon);
    procedure SetEditMask(const Value: string);
    function GetEditMask: string;
    procedure SetMaskType(const Value: TFluiMaskType);
    procedure SetHelperText(const Value: string);
    function GetHelperText: string;
    procedure SetEnabledHelperText(const Value: Boolean);
    procedure SetHelperTextFont(const Value: TFont);
    procedure SetHelperTextAlignment(const Value: TFluiHelperTextAlignment);
    procedure SetValidationState(const Value: TFluiEditValidationState);
    procedure SetErrorColor(const Value: TColor);
    procedure SetSuccessColor(const Value: TColor);
    procedure SetWarningColor(const Value: TColor);
    procedure SetShowClearButton(const Value: Boolean);
    procedure SetShowPasswordToggle(const Value: Boolean);
    procedure SetShowCharCount(const Value: Boolean);
    procedure SetMotion(const Value: TFluiEditMotion);
    procedure MotionChanged(Sender: TObject);
    procedure UpdateMotionTimer;
    procedure MotionTimerTick(Sender: TObject);
    function BlendColor(AColor1, AColor2: TColor; AWeight: Single): TColor;
    function SampleRoundRectPoint(const ARect: TGPRectF; ARadius, AFraction: Single): TGPPointF;
    procedure PaintBorderBeam(AGraphics: TGPGraphics; const ARect: TGPRectF;
      ARadius, APhase: Single; AColorStart, AColorEnd: TColor; AWidth: Single);

    function GetAsFloat: Double;
    procedure SetAsFloat(const Value: Double);
    function GetAsInteger: Int64;
    procedure SetAsInteger(const Value: Int64);
    function GetUnmaskedText: string;

    procedure EditGotFocus(Sender: TObject);
    procedure EditLostFocus(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure EditKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditKeyPress(Sender: TObject; var Key: Char);
    procedure EditKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure EditWindowProc(var Message: TMessage);
    procedure LabelFontChange(Sender: TObject);
    procedure HelperLabelFontChange(Sender: TObject);
    procedure SyncVisualColors;
    procedure UpdateLayout;
    function GetParentSurfaceColor: TColor;
    function GetActiveBorderColor: TColor;
    function GetInputBoxRect: TRect;
    function GetGDIColor(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    function CreateRoundPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
    function IsClearButtonVisible: Boolean;
    function IsPasswordToggleVisible: Boolean;
    procedure DrawPictureGDIPlus(AGraphics: TGPGraphics; const ARect: TRect);
    procedure DrawActionButtons(AGraphics: TGPGraphics; const ABoxRect: TRect);
    procedure DrawCharCounter;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMFluiMotionConfig(var Message: TMessage); message WM_FLUI_MOTION_CONFIG;
  protected
    procedure Paint; override;
    procedure Resize; override;
    procedure SetEnabled(Value: Boolean); override;
    procedure Loaded; override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure CMFontChanged(var Message: TMessage); message CM_FONTCHANGED;
    procedure CMEnabledChanged(var Message: TMessage);
      message CM_ENABLEDCHANGED;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Clear;
    procedure SelectAll;
    procedure TriggerErrorShake;
    function IsValidMask: Boolean;
    property Edit: TMaskEdit read FEdit;
    property EditLabel: TLabel read FLabel;
    property AsFloat: Double read GetAsFloat write SetAsFloat;
    property AsInteger: Int64 read GetAsInteger write SetAsInteger;
    property UnmaskedText: string read GetUnmaskedText;
    property IsFocused: Boolean read FFocused;
  published
    property Rounding: Integer read FRounding write SetRounding default 8;
    property Style: TFluiEditStyle read FStyle write SetStyle default fsNormal;
    property BorderColor: TColor read FBorderColor write SetBorderColor
      default $00D8D8D8;
    property HoverBorderColor: TColor read FHoverBorderColor
      write SetHoverBorderColor default $00AAA1A1;
    property FocusedColor: TColor read FFocusedColor write SetFocusedColor
      default $00FF8000;
    property BackgroundColor: TColor read FBackgroundColor
      write SetBackgroundColor default clWhite;
    property DisabledColor: TColor read FDisabledColor write SetDisabledColor
      default $00F5F4F4;
    property BorderWidth: Single read FBorderWidth write SetBorderWidth;
    property ShowFocusRing: Boolean read FShowFocusRing write SetShowFocusRing
      default True;
    property Text: string read GetText write SetText;
    property MaskType: TFluiMaskType read FMaskType write SetMaskType default mtNone;
    property EditMask: string read GetEditMask write SetEditMask;
    property TextHint: string read GetTextHint write SetTextHint;
    property InnerIcon: TFluiInnerIcon read FInnerIcon write SetInnerIcon;
    property PasswordChar: Char read GetPasswordChar write SetPasswordChar
      default #0;
    property LabelSpacing: Integer read FLabelSpacing write SetLabelSpacing
      default 4;
    property LabelCaption: string read GetLabelCaption write SetLabelCaption;
    property LabelFont: TFont read FLabelFont write SetLabelFont;
    property ReadOnly: Boolean read GetReadOnly write SetReadOnly default False;
    property MaxLength: Integer read GetMaxLength write SetMaxLength default 0;
    property TextHintOpacity: Byte read FTextHintOpacity
      write SetTextHintOpacity default 120;
    property HelperText: string read GetHelperText write SetHelperText;
    property EnabledHelperText: Boolean read FEnabledHelperText
      write SetEnabledHelperText default False;
    property HelperTextFont: TFont read FHelperTextFont write SetHelperTextFont;
    property HelperTextAlignment: TFluiHelperTextAlignment
      read FHelperTextAlignment write SetHelperTextAlignment default haLeft;

    property ValidationState: TFluiEditValidationState read FValidationState
      write SetValidationState default vsNone;
    property ErrorColor: TColor read FErrorColor write SetErrorColor
      default $002626DC;
    property SuccessColor: TColor read FSuccessColor write SetSuccessColor
      default $00699605;
    property WarningColor: TColor read FWarningColor write SetWarningColor
      default $000677D9;
    property ShowClearButton: Boolean read FShowClearButton
      write SetShowClearButton default False;
    property ShowPasswordToggle: Boolean read FShowPasswordToggle
      write SetShowPasswordToggle default False;
    property ShowCharCount: Boolean read FShowCharCount
      write SetShowCharCount default False;
    property Motion: TFluiEditMotion read FMotion write SetMotion;

    property Align;
    property Anchors;
    property Color;
    property Constraints;
    property DoubleBuffered default True;
    property Enabled;
    property Font;
    property ParentColor;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property TabOrder;
    property TabStop default True;
    property Visible;
    property OnChange: TNotifyEvent read FOnChange write FOnChange;
    property OnClick;
    property OnContextPopup;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnGesture;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnStartDock;
    property OnStartDrag;
  end;

procedure Register;

implementation

type
  TEditCracker = class(TMaskEdit);
  TControlColorCracker = class(TControl);

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiEdit4D]);
end;

function ExtractDigits(const AText: string): string;
var
  I: Integer;
begin
  Result := '';
  for I := 1 to Length(AText) do
    if CharInSet(AText[I], ['0'..'9']) then
      Result := Result + AText[I];
end;

function ValidateCPFDigits(const ADigits: string): Boolean;
var
  I, LSum, LRem, LD1, LD2: Integer;
  LAllSame: Boolean;
begin
  Result := False;
  if Length(ADigits) <> 11 then
    Exit;

  LAllSame := True;
  for I := 2 to 11 do
    if ADigits[I] <> ADigits[1] then
    begin
      LAllSame := False;
      Break;
    end;
  if LAllSame then
    Exit;

  LSum := 0;
  for I := 1 to 9 do
    Inc(LSum, (Ord(ADigits[I]) - Ord('0')) * (11 - I));
  LRem := (LSum * 10) mod 11;
  if LRem = 10 then
    LRem := 0;
  LD1 := LRem;

  LSum := 0;
  for I := 1 to 10 do
    Inc(LSum, (Ord(ADigits[I]) - Ord('0')) * (12 - I));
  LRem := (LSum * 10) mod 11;
  if LRem = 10 then
    LRem := 0;
  LD2 := LRem;

  Result := (LD1 = (Ord(ADigits[10]) - Ord('0'))) and
    (LD2 = (Ord(ADigits[11]) - Ord('0')));
end;

function ValidateCNPJDigits(const ADigits: string): Boolean;
const
  W1: array[1..12] of Integer = (5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
  W2: array[1..13] of Integer = (6, 5, 4, 3, 2, 9, 8, 7, 6, 5, 4, 3, 2);
var
  I, LSum, LRem, LD1, LD2: Integer;
  LAllSame: Boolean;
begin
  Result := False;
  if Length(ADigits) <> 14 then
    Exit;

  LAllSame := True;
  for I := 2 to 14 do
    if ADigits[I] <> ADigits[1] then
    begin
      LAllSame := False;
      Break;
    end;
  if LAllSame then
    Exit;

  LSum := 0;
  for I := 1 to 12 do
    Inc(LSum, (Ord(ADigits[I]) - Ord('0')) * W1[I]);
  LRem := LSum mod 11;
  if LRem < 2 then
    LD1 := 0
  else
    LD1 := 11 - LRem;

  LSum := 0;
  for I := 1 to 13 do
    Inc(LSum, (Ord(ADigits[I]) - Ord('0')) * W2[I]);
  LRem := LSum mod 11;
  if LRem < 2 then
    LD2 := 0
  else
    LD2 := 11 - LRem;

  Result := (LD1 = (Ord(ADigits[13]) - Ord('0'))) and
    (LD2 = (Ord(ADigits[14]) - Ord('0')));
end;

{ TFluiInnerIcon }

constructor TFluiInnerIcon.Create(AOwner: TPersistent);
begin
  inherited Create;
  FOwner := AOwner;
  FPicture := TPicture.Create;
  FPicture.OnChange := PictureChanged;
  FPosition := ipLeft;
  FSpacing := 4;
  FScaleMode := smProportional;
  FVisible := True;
end;

destructor TFluiInnerIcon.Destroy;
begin
  FPicture.Free;
  inherited Destroy;
end;

procedure TFluiInnerIcon.Assign(Source: TPersistent);
begin
  if Source is TFluiInnerIcon then
  begin
    FPicture.Assign(TFluiInnerIcon(Source).Picture);
    FPosition := TFluiInnerIcon(Source).Position;
    FSpacing := TFluiInnerIcon(Source).Spacing;
    FScaleMode := TFluiInnerIcon(Source).ScaleMode;
    FVisible := TFluiInnerIcon(Source).Visible;
    Changed;
  end
  else
    inherited Assign(Source);
end;

procedure TFluiInnerIcon.Changed;
begin
  if (FOwner <> nil) and (FOwner is TFluiEdit4D) then
  begin
    TFluiEdit4D(FOwner).UpdateLayout;
    TFluiEdit4D(FOwner).Invalidate;
  end;
end;

function TFluiInnerIcon.GetOwner: TPersistent;
begin
  Result := FOwner;
end;

procedure TFluiInnerIcon.PictureChanged(Sender: TObject);
begin
  Changed;
end;

procedure TFluiInnerIcon.SetPicture(const Value: TPicture);
begin
  FPicture.Assign(Value);
end;

procedure TFluiInnerIcon.SetPosition(const Value: TFluiInnerIconPosition);
begin
  if FPosition <> Value then
  begin
    FPosition := Value;
    Changed;
  end;
end;

procedure TFluiInnerIcon.SetScaleMode(const Value: TFluiInnerIconScaleMode);
begin
  if FScaleMode <> Value then
  begin
    FScaleMode := Value;
    Changed;
  end;
end;

procedure TFluiInnerIcon.SetSpacing(const Value: Integer);
begin
  if FSpacing <> Value then
  begin
    FSpacing := Value;
    Changed;
  end;
end;

procedure TFluiInnerIcon.SetVisible(const Value: Boolean);
begin
  if FVisible <> Value then
  begin
    FVisible := Value;
    Changed;
  end;
end;

{ TFluiEditMotion }

constructor TFluiEditMotion.Create;
begin
  inherited Create;
  FEnabled := True;
  FBorderBeamOnFocus := False;
  FBorderBeamColorStart := $00EB6325;
  FBorderBeamColorEnd := $00ED3A7C;
  FBorderBeamWidth := 2.0;
  FShakeOnError := True;
end;

procedure TFluiEditMotion.Assign(Source: TPersistent);
var
  LSrc: TFluiEditMotion;
begin
  if Source is TFluiEditMotion then
  begin
    LSrc := TFluiEditMotion(Source);
    FEnabled := LSrc.FEnabled;
    FBorderBeamOnFocus := LSrc.FBorderBeamOnFocus;
    FBorderBeamColorStart := LSrc.FBorderBeamColorStart;
    FBorderBeamColorEnd := LSrc.FBorderBeamColorEnd;
    FBorderBeamWidth := LSrc.FBorderBeamWidth;
    FShakeOnError := LSrc.FShakeOnError;
    DoChanged;
  end
  else
    inherited Assign(Source);
end;

procedure TFluiEditMotion.DoChanged;
begin
  if Assigned(FOnChange) then
    FOnChange(Self);
end;

function TFluiEditMotion.IsBorderBeamWidthStored: Boolean;
begin
  Result := Abs(FBorderBeamWidth - 2.0) > 0.001;
end;

procedure TFluiEditMotion.SetEnabled(const Value: Boolean);
begin
  if FEnabled <> Value then
  begin
    FEnabled := Value;
    DoChanged;
  end;
end;

procedure TFluiEditMotion.SetBorderBeamOnFocus(const Value: Boolean);
begin
  if FBorderBeamOnFocus <> Value then
  begin
    FBorderBeamOnFocus := Value;
    DoChanged;
  end;
end;

procedure TFluiEditMotion.SetBorderBeamColorStart(const Value: TColor);
begin
  if FBorderBeamColorStart <> Value then
  begin
    FBorderBeamColorStart := Value;
    DoChanged;
  end;
end;

procedure TFluiEditMotion.SetBorderBeamColorEnd(const Value: TColor);
begin
  if FBorderBeamColorEnd <> Value then
  begin
    FBorderBeamColorEnd := Value;
    DoChanged;
  end;
end;

procedure TFluiEditMotion.SetBorderBeamWidth(const Value: Single);
var
  LVal: Single;
begin
  LVal := EnsureRange(Value, 1.0, 5.0);
  if Abs(FBorderBeamWidth - LVal) > 0.001 then
  begin
    FBorderBeamWidth := LVal;
    DoChanged;
  end;
end;

procedure TFluiEditMotion.SetShakeOnError(const Value: Boolean);
begin
  if FShakeOnError <> Value then
  begin
    FShakeOnError := Value;
    DoChanged;
  end;
end;

{ TFluiEdit4D }

constructor TFluiEdit4D.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle - [csOpaque];
  DoubleBuffered := True;
  Width := 200;
  Height := 40;
  FRounding := 8;
  FStyle := fsNormal;
  FBorderColor := $00D8D8D8;
  FHoverBorderColor := $00AAA1A1; // Zinc-400
  FFocusedColor := $00FF8000;
  FBackgroundColor := clWhite;
  FDisabledColor := $00F5F4F4; // Zinc-100
  FBorderWidth := 1.5;
  FShowFocusRing := True;
  FLabelSpacing := 4;
  FFocused := False;
  FHovered := False;
  TabStop := True;
  Cursor := crIBeam;
  FTextHintOpacity := 120;
  FMaskType := mtNone;
  FFormatting := False;

  FValidationState := vsNone;
  FErrorColor := $002626DC;   // Red-600
  FSuccessColor := $00699605; // Emerald-600
  FWarningColor := $000677D9; // Amber-600
  FShowClearButton := False;
  FShowPasswordToggle := False;
  FPasswordRevealed := False;
  FStoredPasswordChar := #0;
  FShowCharCount := False;
  FClearBtnRect := Rect(0, 0, 0, 0);
  FPassBtnRect := Rect(0, 0, 0, 0);
  FClearBtnHovered := False;
  FPassBtnHovered := False;

  FMotion := TFluiEditMotion.Create;
  FMotion.OnChange := MotionChanged;
  FMotionTimer := nil;
  FBeamPhase := 0.0;
  FShakeActive := False;
  FShakeStartTick := 0;
  FShakeOffsetX := 0.0;

  // 1. Objetos internos
  FLabelFont := TFont.Create;
  FHelperTextFont := TFont.Create;
  FInnerIcon := TFluiInnerIcon.Create(Self);

  FEdit := TMaskEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.ParentFont := False;
  FEdit.BorderStyle := bsNone;
  FEdit.OnEnter := EditGotFocus;
  FEdit.OnExit := EditLostFocus;
  FEdit.OnChange := EditChange;
  FEdit.OnKeyDown := EditKeyDown;
  FEdit.OnKeyPress := EditKeyPress;
  FEdit.OnKeyUp := EditKeyUp;
  FEdit.Color := FBackgroundColor;
  FEdit.TabStop := True;
  FEdit.Cursor := crIBeam;

  FLabel := TLabel.Create(Self);
  FLabel.Parent := Self;
  FLabel.ParentFont := False;
  FLabel.Caption := 'Label';
  FLabel.Visible := False;
  FLabel.Transparent := True;
  FLabel.Font.Size := 10;

  FHelperLabel := TLabel.Create(Self);
  FHelperLabel.Parent := Self;
  FHelperLabel.ParentFont := False;
  FHelperLabel.Caption := '';
  FHelperLabel.Visible := False;
  FHelperLabel.Transparent := True;

  // 2. Hook WindowProc para TextHint customizado
  FOldEditProc := FEdit.WindowProc;
  FEdit.WindowProc := EditWindowProc;

  // 3. Configura fontes
  FLabelFont.OnChange := LabelFontChange;
  FLabel.Font.Assign(FLabelFont);

  FHelperTextFont.Size := 8;
  FHelperTextFont.Color := clGray;
  FHelperTextFont.OnChange := HelperLabelFontChange;
  FHelperLabel.Font.Assign(FHelperTextFont);

  UpdateLayout;
end;

destructor TFluiEdit4D.Destroy;
begin
  FreeAndNil(FMotionTimer);
  FreeAndNil(FMotion);
  if Assigned(FEdit) then
    FEdit.WindowProc := FOldEditProc;
  FHelperTextFont.Free;
  FLabelFont.Free;
  FInnerIcon.Free;
  inherited Destroy;
end;

procedure TFluiEdit4D.Clear;
begin
  if Assigned(FEdit) then
  begin
    FEdit.Clear;
    if FMaskType in [mtDecimal, mtCurrency] then
      EditChange(FEdit);
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SelectAll;
begin
  if Assigned(FEdit) then
    FEdit.SelectAll;
end;

function TFluiEdit4D.GetUnmaskedText: string;
begin
  if not Assigned(FEdit) then
    Exit('');

  case FMaskType of
    mtCPF, mtCNPJ, mtPhone, mtCEP, mtNumbers:
      Result := ExtractDigits(FEdit.Text);
  else
    Result := Trim(FEdit.Text);
  end;
end;

function TFluiEdit4D.GetAsFloat: Double;
var
  LDigits: string;
  LInt: Int64;
begin
  if not Assigned(FEdit) then
    Exit(0.0);

  if FMaskType in [mtDecimal, mtCurrency] then
  begin
    LDigits := ExtractDigits(FEdit.Text);
    if Length(LDigits) > 15 then
      LDigits := Copy(LDigits, 1, 15);
    LInt := StrToInt64Def(LDigits, 0);
    Result := LInt / 100.0;
  end
  else
    Result := StrToFloatDef(Trim(FEdit.Text), 0.0);
end;

procedure TFluiEdit4D.SetAsFloat(const Value: Double);
begin
  if not Assigned(FEdit) then
    Exit;

  FFormatting := True;
  try
    if FMaskType = mtCurrency then
      FEdit.Text := FormatFloat('"R$ " #,##0.00', Value)
    else if FMaskType = mtDecimal then
      FEdit.Text := FormatFloat('#,##0.00', Value)
    else
      FEdit.Text := FloatToStr(Value);
  finally
    FFormatting := False;
  end;
  Invalidate;
end;

function TFluiEdit4D.GetAsInteger: Int64;
begin
  Result := StrToInt64Def(ExtractDigits(GetText), 0);
end;

procedure TFluiEdit4D.SetAsInteger(const Value: Int64);
begin
  SetText(IntToStr(Value));
end;

function TFluiEdit4D.IsValidMask: Boolean;
var
  LDigits, LTrim: string;
  LAtPos, LDotPos: Integer;
  LDateVal: TDateTime;
begin
  LTrim := Trim(GetText);
  LDigits := ExtractDigits(LTrim);

  case FMaskType of
    mtCPF:
      Result := ValidateCPFDigits(LDigits);
    mtCNPJ:
      Result := ValidateCNPJDigits(LDigits);
    mtCEP:
      Result := Length(LDigits) = 8;
    mtPhone:
      Result := (Length(LDigits) = 10) or (Length(LDigits) = 11);
    mtDate:
      Result := TryStrToDate(LTrim, LDateVal);
    mtEmail:
      begin
        LAtPos := Pos('@', LTrim);
        LDotPos := LastDelimiter('.', LTrim);
        Result := (LAtPos > 1) and (LDotPos > LAtPos + 1) and
          (LDotPos < Length(LTrim)) and (Pos(' ', LTrim) = 0);
      end;
  else
    Result := True;
  end;
end;

function TFluiEdit4D.IsClearButtonVisible: Boolean;
begin
  Result := FShowClearButton and Enabled and (not GetReadOnly) and
    (Assigned(FEdit)) and (FEdit.Text <> '') and (FEdit.EditMask = '');
end;

function TFluiEdit4D.IsPasswordToggleVisible: Boolean;
begin
  Result := FShowPasswordToggle and Enabled and
    ((FStoredPasswordChar <> #0) or (Assigned(FEdit) and (FEdit.PasswordChar <> #0)));
end;

procedure TFluiEdit4D.EditChange(Sender: TObject);
var
  LText: string;
  LValue: Double;
begin
  if FFormatting then
    Exit;

  if FMaskType in [mtDecimal, mtCurrency] then
  begin
    FFormatting := True;
    try
      LText := ExtractDigits(FEdit.Text);
      if LText = '' then
        LText := '0'
      else if Length(LText) > 15 then
        LText := Copy(LText, 1, 15);

      LValue := StrToInt64Def(LText, 0) / 100.0;

      if FMaskType = mtCurrency then
        FEdit.Text := FormatFloat('"R$ " #,##0.00', LValue)
      else
        FEdit.Text := FormatFloat('#,##0.00', LValue);

      FEdit.SelStart := Length(FEdit.Text);
    finally
      FFormatting := False;
    end;
  end;

  if FShowClearButton or FShowCharCount then
  begin
    UpdateLayout;
    Invalidate;
  end;

  if Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFluiEdit4D.EditKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Assigned(OnKeyDown) then
    OnKeyDown(Self, Key, Shift);
end;

procedure TFluiEdit4D.EditKeyPress(Sender: TObject; var Key: Char);
var
  LIsControlKey: Boolean;
begin
  // Sempre permite teclas de controle e atalhos (Ctrl+A/C/V/X/Z, Backspace, Enter, Esc)
  LIsControlKey := CharInSet(Key, [#1, #3, #8, #13, #22, #24, #26, #27]);

  if not LIsControlKey then
  begin
    case FMaskType of
      mtLetters:
        if (not Key.IsLetter) and (Key <> ' ') then
          Key := #0;
      mtDecimal, mtCurrency:
        if not CharInSet(Key, ['0'..'9']) then
          Key := #0;
      mtEmail:
        if not CharInSet(Key, ['a'..'z', 'A'..'Z', '0'..'9', '@', '.', '_', '-', '+']) then
          Key := #0;
    end;
  end;

  if Assigned(OnKeyPress) then
    OnKeyPress(Self, Key);
end;

procedure TFluiEdit4D.EditKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Assigned(OnKeyUp) then
    OnKeyUp(Self, Key, Shift);
end;

procedure TFluiEdit4D.EditGotFocus(Sender: TObject);
begin
  FFocused := True;
  UpdateMotionTimer;
  Invalidate;
  if Assigned(FEdit) then
    FEdit.Invalidate;
  if Assigned(OnEnter) then
    OnEnter(Self);
end;

procedure TFluiEdit4D.EditLostFocus(Sender: TObject);
begin
  FFocused := False;
  UpdateMotionTimer;
  Invalidate;
  if Assigned(FEdit) then
    FEdit.Invalidate;
  if Assigned(OnExit) then
    OnExit(Self);
end;

function TFluiEdit4D.GetParentSurfaceColor: TColor;
begin
  if ParentColor and Assigned(Parent) then
    Result := TControlColorCracker(Parent).Color
  else
    Result := Color;
end;

function TFluiEdit4D.GetActiveBorderColor: TColor;
begin
  case FValidationState of
    vsError:   Exit(FErrorColor);
    vsSuccess: Exit(FSuccessColor);
    vsWarning: Exit(FWarningColor);
  end;

  if FFocused then
    Result := FFocusedColor
  else if FHovered and Enabled then
    Result := FHoverBorderColor
  else
    Result := FBorderColor;
end;

function TFluiEdit4D.GetGDIColor(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LColor: Longint;
begin
  LColor := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LColor), GetGValue(LColor),
    GetBValue(LColor));
end;

function TFluiEdit4D.CreateRoundPath(const ARect: TGPRectF;
  ARadius: Single): TGPGraphicsPath;
var
  LDiameter: Single;
begin
  Result := TGPGraphicsPath.Create;
  if (ARect.Width <= 0.0) or (ARect.Height <= 0.0) then
    Exit;

  LDiameter := Max(0.0, ARadius) * 2.0;
  if LDiameter > ARect.Width then
    LDiameter := ARect.Width;
  if LDiameter > ARect.Height then
    LDiameter := ARect.Height;

  if LDiameter < 1.0 then
  begin
    Result.AddRectangle(ARect);
    Exit;
  end;

  Result.StartFigure;
  Result.AddArc(ARect.X, ARect.Y, LDiameter, LDiameter, 180, 90);
  Result.AddArc(ARect.X + ARect.Width - LDiameter, ARect.Y, LDiameter, LDiameter, 270, 90);
  Result.AddArc(ARect.X + ARect.Width - LDiameter, ARect.Y + ARect.Height - LDiameter,
    LDiameter, LDiameter, 0, 90);
  Result.AddArc(ARect.X, ARect.Y + ARect.Height - LDiameter, LDiameter, LDiameter, 90, 90);
  Result.CloseFigure;
end;

function TFluiEdit4D.GetInputBoxRect: TRect;
var
  LBottomReserve: Integer;
begin
  Result := Rect(0, 0, Width, Height);

  if FStyle = fsLabelOnTop then
    Result.Top := FLabel.Height + FLabelSpacing
  else if FStyle = fsOutline then
    Result.Top := FLabel.Height div 2;

  LBottomReserve := 0;
  if FEnabledHelperText or FShowCharCount then
    LBottomReserve := Max(14, FHelperLabel.Height) + 4;

  Result.Bottom := Result.Bottom - LBottomReserve;
  if Result.Bottom < Result.Top + 16 then
    Result.Bottom := Result.Top + 16;

  if Abs(FShakeOffsetX) > 0.25 then
  begin
    Inc(Result.Left, Round(FShakeOffsetX));
    Inc(Result.Right, Round(FShakeOffsetX));
  end;
end;

procedure TFluiEdit4D.SyncVisualColors;
begin
  if Assigned(FEdit) then
  begin
    if Enabled then
      FEdit.Color := FBackgroundColor
    else
      FEdit.Color := FDisabledColor;
  end;

  if Assigned(FHelperLabel) then
  begin
    case FValidationState of
      vsError:   FHelperLabel.Font.Color := FErrorColor;
      vsSuccess: FHelperLabel.Font.Color := FSuccessColor;
      vsWarning: FHelperLabel.Font.Color := FWarningColor;
    else
      FHelperLabel.Font.Color := FHelperTextFont.Color;
    end;
  end;
end;

function TFluiEdit4D.GetEditMask: string;
begin
  if Assigned(FEdit) then
    Result := FEdit.EditMask
  else
    Result := '';
end;

function TFluiEdit4D.GetHelperText: string;
begin
  if Assigned(FHelperLabel) then
    Result := FHelperLabel.Caption
  else
    Result := '';
end;

function TFluiEdit4D.GetLabelCaption: string;
begin
  if Assigned(FLabel) then
    Result := FLabel.Caption
  else
    Result := '';
end;

function TFluiEdit4D.GetMaxLength: Integer;
begin
  if Assigned(FEdit) then
    Result := FEdit.MaxLength
  else
    Result := 0;
end;

function TFluiEdit4D.GetPasswordChar: Char;
begin
  if FStoredPasswordChar <> #0 then
    Result := FStoredPasswordChar
  else if Assigned(FEdit) then
    Result := FEdit.PasswordChar
  else
    Result := #0;
end;

function TFluiEdit4D.GetReadOnly: Boolean;
begin
  if Assigned(FEdit) then
    Result := FEdit.ReadOnly
  else
    Result := False;
end;

function TFluiEdit4D.GetText: string;
begin
  if Assigned(FEdit) then
    Result := FEdit.Text
  else
    Result := '';
end;

procedure TFluiEdit4D.HelperLabelFontChange(Sender: TObject);
begin
  if Assigned(FHelperLabel) and Assigned(FHelperTextFont) then
  begin
    FHelperLabel.Font.Assign(FHelperTextFont);
    SyncVisualColors;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.LabelFontChange(Sender: TObject);
begin
  if Assigned(FLabel) and Assigned(FLabelFont) then
  begin
    FLabel.Font.Assign(FLabelFont);
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  if not FHovered then
  begin
    FHovered := True;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  FHovered := False;
  FClearBtnHovered := False;
  FPassBtnHovered := False;

  FMotion := TFluiEditMotion.Create;
  FMotion.OnChange := MotionChanged;
  FMotionTimer := nil;
  FBeamPhase := 0.0;
  FShakeActive := False;
  FShakeStartTick := 0;
  FShakeOffsetX := 0.0;
  Cursor := crIBeam;
  Invalidate;
end;

procedure TFluiEdit4D.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  LNewClear, LNewPass: Boolean;
begin
  inherited MouseMove(Shift, X, Y);
  LNewClear := IsClearButtonVisible and PtInRect(FClearBtnRect, Point(X, Y));
  LNewPass := IsPasswordToggleVisible and PtInRect(FPassBtnRect, Point(X, Y));

  if LNewClear or LNewPass then
    Cursor := crHandPoint
  else
    Cursor := crIBeam;

  if (LNewClear <> FClearBtnHovered) or (LNewPass <> FPassBtnHovered) then
  begin
    FClearBtnHovered := LNewClear;
    FPassBtnHovered := LNewPass;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  LPt: TPoint;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button = mbLeft then
  begin
    LPt := Point(X, Y);

    if IsClearButtonVisible and PtInRect(FClearBtnRect, LPt) then
    begin
      Clear;
      if Assigned(FEdit) and FEdit.CanFocus then
        FEdit.SetFocus;
      Exit;
    end;

    if IsPasswordToggleVisible and PtInRect(FPassBtnRect, LPt) then
    begin
      FPasswordRevealed := not FPasswordRevealed;
      if Assigned(FEdit) then
      begin
        if FPasswordRevealed then
          FEdit.PasswordChar := #0
        else
          FEdit.PasswordChar := FStoredPasswordChar;
      end;
      Invalidate;
      if Assigned(FEdit) and FEdit.CanFocus then
        FEdit.SetFocus;
      Exit;
    end;
  end;

  if Assigned(FEdit) and FEdit.CanFocus then
    FEdit.SetFocus;
end;

procedure TFluiEdit4D.WMSetFocus(var Message: TWMSetFocus);
begin
  if Assigned(FEdit) and FEdit.CanFocus then
    FEdit.SetFocus;
end;

procedure TFluiEdit4D.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TFluiEdit4D.DrawPictureGDIPlus(AGraphics: TGPGraphics;
  const ARect: TRect);
var
  LMemStream: TMemoryStream;
  LStreamAdapter: IStream;
  LGPImage: TGPImage;
begin
  if not (Assigned(FInnerIcon.Picture.Graphic) and
     (not FInnerIcon.Picture.Graphic.Empty)) then
    Exit;

  LMemStream := TMemoryStream.Create;
  try
    FInnerIcon.Picture.Graphic.SaveToStream(LMemStream);
    LMemStream.Position := 0;
    LStreamAdapter := TStreamAdapter.Create(LMemStream, soReference);
    LGPImage := TGPImage.Create(LStreamAdapter);
    try
      if LGPImage.GetLastStatus = Ok then
      begin
        AGraphics.SetInterpolationMode(InterpolationModeHighQualityBicubic);
        AGraphics.DrawImage(LGPImage, ARect.Left, ARect.Top,
          ARect.Right - ARect.Left, ARect.Bottom - ARect.Top);
      end
      else
        Canvas.StretchDraw(ARect, FInnerIcon.Picture.Graphic);
    finally
      LGPImage.Free;
    end;
  finally
    LMemStream.Free;
  end;
end;

procedure TFluiEdit4D.DrawActionButtons(AGraphics: TGPGraphics;
  const ABoxRect: TRect);
var
  LCx, LCy: Single;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
begin
  // Botao limpar (X)
  if IsClearButtonVisible and (not IsRectEmpty(FClearBtnRect)) then
  begin
    LCx := (FClearBtnRect.Left + FClearBtnRect.Right) / 2.0;
    LCy := (FClearBtnRect.Top + FClearBtnRect.Bottom) / 2.0;

    if FClearBtnHovered then
    begin
      LBrush := TGPSolidBrush.Create(MakeColor(35, 24, 24, 27));
      try
        AGraphics.FillEllipse(LBrush, FClearBtnRect.Left * 1.0,
          FClearBtnRect.Top * 1.0,
          (FClearBtnRect.Right - FClearBtnRect.Left) * 1.0,
          (FClearBtnRect.Bottom - FClearBtnRect.Top) * 1.0);
      finally
        LBrush.Free;
      end;
    end;

    if FClearBtnHovered then
      LPen := TGPPen.Create(MakeColor(235, 24, 24, 27), 1.6)
    else
      LPen := TGPPen.Create(MakeColor(165, 113, 113, 122), 1.4);
    try
      LPen.SetStartCap(LineCapRound);
      LPen.SetEndCap(LineCapRound);
      AGraphics.DrawLine(LPen, LCx - 3.2, LCy - 3.2, LCx + 3.2, LCy + 3.2);
      AGraphics.DrawLine(LPen, LCx + 3.2, LCy - 3.2, LCx - 3.2, LCy + 3.2);
    finally
      LPen.Free;
    end;
  end;

  // Botao alternar visibilidade de senha (Olho vetorial GDI+)
  if IsPasswordToggleVisible and (not IsRectEmpty(FPassBtnRect)) then
  begin
    LCx := (FPassBtnRect.Left + FPassBtnRect.Right) / 2.0;
    LCy := (FPassBtnRect.Top + FPassBtnRect.Bottom) / 2.0;

    if FPassBtnHovered then
    begin
      LBrush := TGPSolidBrush.Create(MakeColor(30, 37, 99, 235));
      try
        AGraphics.FillEllipse(LBrush, FPassBtnRect.Left * 1.0,
          FPassBtnRect.Top * 1.0,
          (FPassBtnRect.Right - FPassBtnRect.Left) * 1.0,
          (FPassBtnRect.Bottom - FPassBtnRect.Top) * 1.0);
      finally
        LBrush.Free;
      end;
    end;

    if FPassBtnHovered or FPasswordRevealed then
      LPen := TGPPen.Create(GetGDIColor(FFocusedColor, 230), 1.5)
    else
      LPen := TGPPen.Create(MakeColor(180, 113, 113, 122), 1.4);
    try
      LPen.SetStartCap(LineCapRound);
      LPen.SetEndCap(LineCapRound);

      // Contorno do olho
      AGraphics.DrawArc(LPen, LCx - 7.0, LCy - 4.5, 14.0, 9.0, 180, 180);
      AGraphics.DrawArc(LPen, LCx - 7.0, LCy - 4.5, 14.0, 9.0, 0, 180);
      // Pupila
      AGraphics.DrawEllipse(LPen, LCx - 2.2, LCy - 2.2, 4.4, 4.4);
      // Barra diagonal quando oculto
      if not FPasswordRevealed then
        AGraphics.DrawLine(LPen, LCx - 6.0, LCy + 5.2, LCx + 6.0, LCy - 5.2);
    finally
      LPen.Free;
    end;
  end;
end;

procedure TFluiEdit4D.DrawCharCounter;
var
  LCounterText: string;
  LRect: TRect;
  LLen: Integer;
begin
  if not FShowCharCount then
    Exit;

  LLen := Length(GetText);
  if GetMaxLength > 0 then
    LCounterText := Format('%d/%d', [LLen, GetMaxLength])
  else
    LCounterText := IntToStr(LLen);

  Canvas.Brush.Style := bsClear;
  Canvas.Font.Assign(FHelperTextFont);
  if (GetMaxLength > 0) and (LLen >= GetMaxLength) then
    Canvas.Font.Color := FErrorColor;

  LRect := Rect(4, Self.Height - Max(14, FHelperLabel.Height) - 1,
    Self.Width - 4, Self.Height);
  DrawText(Canvas.Handle, PChar(LCounterText), -1, LRect,
    DT_RIGHT or DT_VCENTER or DT_SINGLELINE);
end;

procedure TFluiEdit4D.Paint;
var
  LGraphics: TGPGraphics;
  LPath, LRingPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  LRound: Single;
  LRect: TRect;
  LBoxRectF, LRingRectF: TGPRectF;
  LBorderColor: TColor;
  LFillColor: TColor;
  LInset: Single;
  LIconRect: TRect;
  LIconWidth, LIconHeight, LMaxIconH: Integer;
  LScale: Single;
  LRightReserve: Integer;
  LCutoutLeft, LCutoutW: Single;
begin
  if (Width <= 1) or (Height <= 1) then
    Exit;

  // 0. Limpa fundo externo com a cor da superficie pai (evita cantos serrilhados/desalinhados)
  Canvas.Brush.Color := GetParentSurfaceColor;
  Canvas.FillRect(ClientRect);

  LRect := GetInputBoxRect;
  LBorderColor := GetActiveBorderColor;
  if Enabled then
    LFillColor := FBackgroundColor
  else
    LFillColor := FDisabledColor;

  LGraphics := TGPGraphics.Create(Canvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeHighQuality);
    LGraphics.SetPixelOffsetMode(PixelOffsetModeHighQuality);

    LInset := Max(1.0, FBorderWidth);
    if FShowFocusRing then
      LInset := Max(LInset, 2.5);

    LBoxRectF := MakeRect(
      LRect.Left + LInset,
      LRect.Top + LInset,
      Max(1.0, (LRect.Right - LRect.Left) - (LInset * 2.0)),
      Max(1.0, (LRect.Bottom - LRect.Top) - (LInset * 2.0))
    );

    LRound := Max(0, FRounding) / 2.0;
    if LRound > (LBoxRectF.Height / 2.0) then
      LRound := LBoxRectF.Height / 2.0;
    if LRound > (LBoxRectF.Width / 2.0) then
      LRound := LBoxRectF.Width / 2.0;

    // 1. Focus Ring suave (estilo Shadcn / FLUI)
    if FShowFocusRing and FFocused and Enabled then
    begin
      LRingRectF := MakeRect(LBoxRectF.X - 1.5, LBoxRectF.Y - 1.5,
        LBoxRectF.Width + 3.0, LBoxRectF.Height + 3.0);
      LRingPath := CreateRoundPath(LRingRectF, LRound + 1.5);
      try
        LPen := TGPPen.Create(GetGDIColor(LBorderColor, 65), 3.0);
        try
          LGraphics.DrawPath(LPen, LRingPath);
        finally
          LPen.Free;
        end;
      finally
        LRingPath.Free;
      end;
    end;

    // 2. Fundo e borda do campo
    LPath := CreateRoundPath(LBoxRectF, LRound);
    try
      LBrush := TGPSolidBrush.Create(GetGDIColor(LFillColor));
      try
        LGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;

      if FBorderWidth > 0.05 then
      begin
        LPen := TGPPen.Create(GetGDIColor(LBorderColor), FBorderWidth);
        try
          LGraphics.DrawPath(LPen, LPath);
        finally
          LPen.Free;
        end;
      end;

      // 2b. Animated BorderBeam ao redor da borda quando focado
      if Assigned(FMotion) and FMotion.Enabled and FMotion.BorderBeamOnFocus and
         FFocused and Enabled then
      begin
        PaintBorderBeam(
          LGraphics,
          LBoxRectF,
          LRound,
          FBeamPhase,
          FMotion.BorderBeamColorStart,
          FMotion.BorderBeamColorEnd,
          FMotion.BorderBeamWidth
        );
      end;

      // 3. Recorte limpo da borda sob o Label no estilo fsOutline
      if (FStyle = fsOutline) and FLabel.Visible and (FLabel.Caption <> '') then
      begin
        LCutoutLeft := Max(LBoxRectF.X + LRound + 2.0, FLabel.Left - 4.0);
        LCutoutW := FLabel.Width + 8.0;
        LBrush := TGPSolidBrush.Create(GetGDIColor(GetParentSurfaceColor));
        try
          LGraphics.FillRectangle(LBrush, LCutoutLeft, LBoxRectF.Y - 3.0,
            LCutoutW, 6.0);
        finally
          LBrush.Free;
        end;
      end;
    finally
      LPath.Free;
    end;

    // 4. Icone Interno (GDI+ com canal alfa)
    if FInnerIcon.Visible and (FInnerIcon.Picture.Graphic <> nil) and
       (not FInnerIcon.Picture.Graphic.Empty) then
    begin
      LMaxIconH := Max(12, (LRect.Bottom - LRect.Top) - 12);
      LIconHeight := LMaxIconH;
      LIconWidth := LIconHeight;

      case FInnerIcon.ScaleMode of
        smOriginal:
          begin
            LIconWidth := Min(FInnerIcon.Picture.Width, LMaxIconH * 2);
            LIconHeight := Min(FInnerIcon.Picture.Height, LMaxIconH);
          end;
        smStretch:
          ;
        smProportional:
          begin
            if FInnerIcon.Picture.Height > 0 then
              LScale := LIconHeight / FInnerIcon.Picture.Height
            else
              LScale := 1.0;
            LIconWidth := Max(8, Round(FInnerIcon.Picture.Width * LScale));
          end;
      end;

      LRightReserve := 0;
      if IsPasswordToggleVisible then
        Inc(LRightReserve, 24);
      if IsClearButtonVisible then
        Inc(LRightReserve, 24);

      if FInnerIcon.Position = ipLeft then
        LIconRect.Left := Max(10, (FRounding div 2) + 8)
      else
        LIconRect.Left := Self.Width - Max(10, (FRounding div 2) + 8) -
          LRightReserve - LIconWidth;

      LIconRect.Top := LRect.Top + ((LRect.Bottom - LRect.Top) - LIconHeight) div 2;
      LIconRect.Right := LIconRect.Left + LIconWidth;
      LIconRect.Bottom := LIconRect.Top + LIconHeight;

      DrawPictureGDIPlus(LGraphics, LIconRect);
    end;

    // 5. Botoes auxiliares internos (Limpar / Ver Senha)
    DrawActionButtons(LGraphics, LRect);
  finally
    LGraphics.Free;
  end;

  // 6. Contador de caracteres no rodape
  DrawCharCounter;
end;

procedure TFluiEdit4D.Resize;
begin
  inherited Resize;
  UpdateLayout;
  Invalidate;
end;

procedure TFluiEdit4D.SetBackgroundColor(const Value: TColor);
begin
  if FBackgroundColor <> Value then
  begin
    FBackgroundColor := Value;
    SyncVisualColors;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetDisabledColor(const Value: TColor);
begin
  if FDisabledColor <> Value then
  begin
    FDisabledColor := Value;
    SyncVisualColors;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetBorderColor(const Value: TColor);
begin
  if FBorderColor <> Value then
  begin
    FBorderColor := Value;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetHoverBorderColor(const Value: TColor);
begin
  if FHoverBorderColor <> Value then
  begin
    FHoverBorderColor := Value;
    if FHovered then
      Invalidate;
  end;
end;

procedure TFluiEdit4D.SetBorderWidth(const Value: Single);
var
  LVal: Single;
begin
  LVal := Max(0.0, Value);
  if FBorderWidth <> LVal then
  begin
    FBorderWidth := LVal;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetShowFocusRing(const Value: Boolean);
begin
  if FShowFocusRing <> Value then
  begin
    FShowFocusRing := Value;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetEditMask(const Value: string);
begin
  if Assigned(FEdit) then
    FEdit.EditMask := Value;
end;

procedure TFluiEdit4D.SetEnabled(Value: Boolean);
begin
  inherited SetEnabled(Value);
  if Assigned(FEdit) then
    FEdit.Enabled := Value;
  if Assigned(FLabel) then
    FLabel.Enabled := Value;
  if Assigned(FHelperLabel) then
    FHelperLabel.Enabled := Value;
  SyncVisualColors;
  Invalidate;
end;

procedure TFluiEdit4D.SetEnabledHelperText(const Value: Boolean);
begin
  if FEnabledHelperText <> Value then
  begin
    FEnabledHelperText := Value;
    FHelperLabel.Visible := Value and (FHelperLabel.Caption <> '');
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetFocusedColor(const Value: TColor);
begin
  if FFocusedColor <> Value then
  begin
    FFocusedColor := Value;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetHelperText(const Value: string);
begin
  FHelperLabel.Caption := Value;
  FHelperLabel.Visible := FEnabledHelperText and (Value <> '');
  UpdateLayout;
  Invalidate;
end;

procedure TFluiEdit4D.SetHelperTextFont(const Value: TFont);
begin
  if Assigned(FHelperTextFont) then
    FHelperTextFont.Assign(Value);
end;

procedure TFluiEdit4D.SetHelperTextAlignment(const Value: TFluiHelperTextAlignment);
begin
  if FHelperTextAlignment <> Value then
  begin
    FHelperTextAlignment := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetValidationState(const Value: TFluiEditValidationState);
begin
  if FValidationState <> Value then
  begin
    FValidationState := Value;
    SyncVisualColors;
    if (Value = vsError) and Assigned(FMotion) and FMotion.Enabled and FMotion.ShakeOnError and
       (not (csLoading in ComponentState)) and (not (csDesigning in ComponentState)) then
      TriggerErrorShake
    else
      Invalidate;
  end;
end;

procedure TFluiEdit4D.SetErrorColor(const Value: TColor);
begin
  if FErrorColor <> Value then
  begin
    FErrorColor := Value;
    SyncVisualColors;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetSuccessColor(const Value: TColor);
begin
  if FSuccessColor <> Value then
  begin
    FSuccessColor := Value;
    SyncVisualColors;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetWarningColor(const Value: TColor);
begin
  if FWarningColor <> Value then
  begin
    FWarningColor := Value;
    SyncVisualColors;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetShowClearButton(const Value: Boolean);
begin
  if FShowClearButton <> Value then
  begin
    FShowClearButton := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetShowPasswordToggle(const Value: Boolean);
begin
  if FShowPasswordToggle <> Value then
  begin
    FShowPasswordToggle := Value;
    if (not FShowPasswordToggle) and FPasswordRevealed then
    begin
      FPasswordRevealed := False;
      if Assigned(FEdit) then
        FEdit.PasswordChar := FStoredPasswordChar;
    end;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetShowCharCount(const Value: Boolean);
begin
  if FShowCharCount <> Value then
  begin
    FShowCharCount := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetMotion(const Value: TFluiEditMotion);
begin
  FMotion.Assign(Value);
end;

procedure TFluiEdit4D.MotionChanged(Sender: TObject);
begin
  if not FMotion.Enabled then
  begin
    FShakeActive := False;
    if Abs(FShakeOffsetX) > 0.01 then
    begin
      FShakeOffsetX := 0.0;
      UpdateLayout;
    end;
  end;
  UpdateMotionTimer;
  Invalidate;
end;

procedure TFluiEdit4D.TriggerErrorShake;
begin
  if (csDesigning in ComponentState) or (Assigned(FMotion) and (not FMotion.Enabled)) then
  begin
    Invalidate;
    Exit;
  end;

  FShakeActive := True;
  FShakeStartTick := GetTickCount;
  FShakeOffsetX := 0.0;
  UpdateMotionTimer;
  Invalidate;
end;

procedure TFluiEdit4D.UpdateMotionTimer;
var
  LNeedsBeam, LNeedsTimer: Boolean;
begin
  if csDesigning in ComponentState then
  begin
    if Assigned(FMotionTimer) then
      FMotionTimer.Enabled := False;
    Exit;
  end;

  LNeedsBeam := Assigned(FMotion) and FMotion.Enabled and FMotion.BorderBeamOnFocus and
    FFocused and Enabled and Visible and HandleAllocated;
  LNeedsTimer := Assigned(FMotion) and FMotion.Enabled and (LNeedsBeam or FShakeActive);

  if LNeedsTimer then
  begin
    if FMotionTimer = nil then
    begin
      FMotionTimer := TTimer.Create(nil);
      FMotionTimer.Interval := 16;
      FMotionTimer.OnTimer := MotionTimerTick;
    end;
    if not FMotionTimer.Enabled then
      FMotionTimer.Enabled := True;
  end
  else if Assigned(FMotionTimer) and FMotionTimer.Enabled then
    FMotionTimer.Enabled := False;
end;

procedure TFluiEdit4D.MotionTimerTick(Sender: TObject);
const
  SHAKE_DURATION_MS = 380.0;
var
  LElapsed, LT: Single;
  LNeedsPaint: Boolean;
begin
  if (csDesigning in ComponentState) or (not Assigned(FMotion)) or (not FMotion.Enabled) then
  begin
    if Assigned(FMotionTimer) then
      FMotionTimer.Enabled := False;
    Exit;
  end;

  LNeedsPaint := False;

  if FShakeActive then
  begin
    LElapsed := GetTickCount - FShakeStartTick;
    if LElapsed >= SHAKE_DURATION_MS then
    begin
      FShakeActive := False;
      FShakeOffsetX := 0.0;
      UpdateLayout;
    end
    else
    begin
      LT := LElapsed / SHAKE_DURATION_MS;
      FShakeOffsetX := Sin(LT * Pi * 6.0) * (1.0 - LT) * 5.0;
      UpdateLayout;
    end;
    LNeedsPaint := True;
  end;

  if FMotion.BorderBeamOnFocus and FFocused and Enabled then
  begin
    FBeamPhase := FBeamPhase + 0.0085;
    if FBeamPhase >= 1.0 then
      FBeamPhase := FBeamPhase - 1.0;
    LNeedsPaint := True;
  end;

  if LNeedsPaint then
    Invalidate;

  UpdateMotionTimer;
end;

function TFluiEdit4D.BlendColor(AColor1, AColor2: TColor; AWeight: Single): TColor;
var
  C1, C2: COLORREF;
  LW: Single;
  R, G, B: Byte;
begin
  LW := EnsureRange(AWeight, 0.0, 1.0);
  C1 := ColorToRGB(AColor1);
  C2 := ColorToRGB(AColor2);
  R := Byte(EnsureRange(Round(GetRValue(C1) * (1.0 - LW) + GetRValue(C2) * LW), 0, 255));
  G := Byte(EnsureRange(Round(GetGValue(C1) * (1.0 - LW) + GetGValue(C2) * LW), 0, 255));
  B := Byte(EnsureRange(Round(GetBValue(C1) * (1.0 - LW) + GetBValue(C2) * LW), 0, 255));
  Result := RGB(R, G, B);
end;

function TFluiEdit4D.SampleRoundRectPoint(const ARect: TGPRectF;
  ARadius, AFraction: Single): TGPPointF;
var
  LR, LTopW, LSideH, LArcLen, LPerim, LDist, LAng: Single;
begin
  LR := Min(ARadius, Min(ARect.Width, ARect.Height) * 0.5);
  if LR < 0.0 then
    LR := 0.0;
  LTopW := Max(0.0, ARect.Width - 2.0 * LR);
  LSideH := Max(0.0, ARect.Height - 2.0 * LR);
  LArcLen := 0.5 * Pi * LR;
  LPerim := 2.0 * (LTopW + LSideH) + 4.0 * LArcLen;
  if LPerim <= 0.001 then
  begin
    Result := MakePoint(ARect.X, ARect.Y);
    Exit;
  end;

  LDist := Frac(AFraction);
  if LDist < 0.0 then
    LDist := LDist + 1.0;
  LDist := LDist * LPerim;

  if LDist <= LTopW then
    Exit(MakePoint(ARect.X + LR + LDist, ARect.Y));
  LDist := LDist - LTopW;

  if LDist <= LArcLen then
  begin
    LAng := -0.5 * Pi + (LDist / Max(0.001, LArcLen)) * (0.5 * Pi);
    Exit(MakePoint(ARect.X + ARect.Width - LR + Cos(LAng) * LR, ARect.Y + LR + Sin(LAng) * LR));
  end;
  LDist := LDist - LArcLen;

  if LDist <= LSideH then
    Exit(MakePoint(ARect.X + ARect.Width, ARect.Y + LR + LDist));
  LDist := LDist - LSideH;

  if LDist <= LArcLen then
  begin
    LAng := (LDist / Max(0.001, LArcLen)) * (0.5 * Pi);
    Exit(MakePoint(ARect.X + ARect.Width - LR + Cos(LAng) * LR, ARect.Y + ARect.Height - LR + Sin(LAng) * LR));
  end;
  LDist := LDist - LArcLen;

  if LDist <= LTopW then
    Exit(MakePoint(ARect.X + ARect.Width - LR - LDist, ARect.Y + ARect.Height));
  LDist := LDist - LTopW;

  if LDist <= LArcLen then
  begin
    LAng := 0.5 * Pi + (LDist / Max(0.001, LArcLen)) * (0.5 * Pi);
    Exit(MakePoint(ARect.X + LR + Cos(LAng) * LR, ARect.Y + ARect.Height - LR + Sin(LAng) * LR));
  end;
  LDist := LDist - LArcLen;

  if LDist <= LSideH then
    Exit(MakePoint(ARect.X, ARect.Y + ARect.Height - LR - LDist));
  LDist := LDist - LSideH;

  LAng := Pi + (LDist / Max(0.001, LArcLen)) * (0.5 * Pi);
  Result := MakePoint(ARect.X + LR + Cos(LAng) * LR, ARect.Y + LR + Sin(LAng) * LR);
end;

procedure TFluiEdit4D.PaintBorderBeam(AGraphics: TGPGraphics;
  const ARect: TGPRectF; ARadius, APhase: Single;
  AColorStart, AColorEnd: TColor; AWidth: Single);
const
  STEPS = 24;
  ARC_FRAC = 0.24;
var
  I: Integer;
  LT1, LT2, LMix, LAlphaF: Single;
  LP1, LP2: TGPPointF;
  LCol: TColor;
  LPen: TGPPen;
  LAlpha: Byte;
begin
  if (ARect.Width <= 4.0) or (ARect.Height <= 4.0) then
    Exit;

  for I := 0 to STEPS - 1 do
  begin
    LT1 := APhase - ARC_FRAC + (I / STEPS) * ARC_FRAC;
    LT2 := APhase - ARC_FRAC + ((I + 1) / STEPS) * ARC_FRAC;
    LMix := (I + 0.5) / STEPS;
    LAlphaF := Sin(LMix * Pi);
    LAlpha := Byte(EnsureRange(Round(LAlphaF * 240.0), 0, 240));
    if LAlpha < 8 then
      Continue;

    LCol := BlendColor(AColorStart, AColorEnd, LMix);
    LP1 := SampleRoundRectPoint(ARect, ARadius, LT1);
    LP2 := SampleRoundRectPoint(ARect, ARadius, LT2);

    LPen := TGPPen.Create(GetGDIColor(LCol, LAlpha), AWidth);
    try
      LPen.SetStartCap(LineCapRound);
      LPen.SetEndCap(LineCapRound);
      AGraphics.DrawLine(LPen, LP1, LP2);
    finally
      LPen.Free;
    end;
  end;
end;

procedure TFluiEdit4D.WMFluiMotionConfig(var Message: TMessage);
begin
  if Assigned(FMotion) then
  begin
    FMotion.FEnabled := (Message.WParam <> 0);
    if (Message.LParam and $400) <> 0 then
      FMotion.FBorderBeamOnFocus := (Message.LParam and $100) <> 0;
    if not FMotion.FEnabled then
    begin
      FShakeActive := False;
      if Abs(FShakeOffsetX) > 0.01 then
      begin
        FShakeOffsetX := 0.0;
        UpdateLayout;
      end;
    end;
    UpdateMotionTimer;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetInnerIcon(const Value: TFluiInnerIcon);
begin
  if Assigned(FInnerIcon) then
    FInnerIcon.Assign(Value);
end;

procedure TFluiEdit4D.SetLabelCaption(const Value: string);
begin
  FLabel.Caption := Value;
  UpdateLayout;
  Invalidate;
end;

procedure TFluiEdit4D.SetLabelFont(const Value: TFont);
begin
  if Assigned(FLabelFont) then
    FLabelFont.Assign(Value);
end;

procedure TFluiEdit4D.SetLabelSpacing(const Value: Integer);
begin
  if FLabelSpacing <> Value then
  begin
    FLabelSpacing := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetTextHintOpacity(const Value: Byte);
begin
  if FTextHintOpacity <> Value then
  begin
    FTextHintOpacity := Value;
    if Assigned(FEdit) then
      FEdit.Invalidate;
  end;
end;

procedure TFluiEdit4D.SetTextHint(const Value: string);
begin
  if FTextHint <> Value then
  begin
    FTextHint := Value;
    if Assigned(FEdit) then
      FEdit.Invalidate;
  end;
end;

function TFluiEdit4D.GetTextHint: string;
begin
  Result := FTextHint;
end;

procedure TFluiEdit4D.EditWindowProc(var Message: TMessage);
var
  LDC: HDC;
  LGraphics: TGPGraphics;
  LBrush: TGPSolidBrush;
  LFont: TGPFont;
  LFamily: TGPFontFamily;
  LFormat: TGPStringFormat;
  LColor: Longint;
  LRectF: TGPRectF;
begin
  FOldEditProc(Message);

  if (Message.Msg = WM_PAINT) and Assigned(FEdit) and FEdit.HandleAllocated and
     (FEdit.Text = '') and (FTextHint <> '') and (FEdit.EditMask = '') then
  begin
    LDC := GetDC(FEdit.Handle);
    if LDC <> 0 then
    try
      LGraphics := TGPGraphics.Create(LDC);
      try
        LGraphics.SetTextRenderingHint(TextRenderingHintClearTypeGridFit);
        LFamily := TGPFontFamily.Create(FEdit.Font.Name);
        try
          if LFamily.GetLastStatus <> Ok then
          begin
            LFamily.Free;
            LFamily := TGPFontFamily.Create('Segoe UI');
            if LFamily.GetLastStatus <> Ok then
            begin
              LFamily.Free;
              LFamily := TGPFontFamily.Create('Arial');
            end;
          end;

          LFont := TGPFont.Create(LFamily, Max(7.0, Single(FEdit.Font.Size)),
            FontStyleRegular, UnitPoint);
          try
            LColor := ColorToRGB(FEdit.Font.Color);
            LBrush := TGPSolidBrush.Create(MakeColor(FTextHintOpacity,
              GetRValue(LColor), GetGValue(LColor), GetBValue(LColor)));
            try
              LFormat := TGPStringFormat.Create;
              try
                LFormat.SetLineAlignment(StringAlignmentCenter);
                LFormat.SetFormatFlags(StringFormatFlagsNoWrap);
                LFormat.SetTrimming(StringTrimmingEllipsisCharacter);
                case TEditCracker(FEdit).Alignment of
                  taRightJustify: LFormat.SetAlignment(StringAlignmentFar);
                  taCenter:       LFormat.SetAlignment(StringAlignmentCenter);
                else
                  LFormat.SetAlignment(StringAlignmentNear);
                end;

                LRectF := MakeRect(0.0, 0.0, FEdit.ClientWidth * 1.0,
                  FEdit.ClientHeight * 1.0);
                LGraphics.DrawString(FTextHint, -1, LFont, LRectF, LFormat, LBrush);
              finally
                LFormat.Free;
              end;
            finally
              LBrush.Free;
            end;
          finally
            LFont.Free;
          end;
        finally
          LFamily.Free;
        end;
      finally
        LGraphics.Free;
      end;
    finally
      ReleaseDC(FEdit.Handle, LDC);
    end;
  end;
end;

procedure TFluiEdit4D.SetMaxLength(const Value: Integer);
begin
  if Assigned(FEdit) then
  begin
    FEdit.MaxLength := Value;
    if FShowCharCount then
      Invalidate;
  end;
end;

procedure TFluiEdit4D.SetPasswordChar(const Value: Char);
begin
  FStoredPasswordChar := Value;
  FPasswordRevealed := False;
  if Assigned(FEdit) then
    FEdit.PasswordChar := Value;
  UpdateLayout;
  Invalidate;
end;

procedure TFluiEdit4D.SetReadOnly(const Value: Boolean);
begin
  if Assigned(FEdit) then
    FEdit.ReadOnly := Value;
  UpdateLayout;
  Invalidate;
end;

procedure TFluiEdit4D.SetMaskType(const Value: TFluiMaskType);
begin
  if FMaskType <> Value then
  begin
    FMaskType := Value;
    TEditCracker(FEdit).NumbersOnly := False;
    FEdit.EditMask := '';
    TEditCracker(FEdit).Alignment := taLeftJustify;

    case FMaskType of
      mtNone:     ;
      mtCPF:      FEdit.EditMask := '!999.999.999-99;1;_';
      mtCNPJ:     FEdit.EditMask := '!99.999.999/9999-99;1;_';
      mtDate:     FEdit.EditMask := '!99/99/9999;1;_';
      mtPhone:    FEdit.EditMask := '!(99) 99999-9999;1;_';
      mtCEP:      FEdit.EditMask := '!99999-999;1;_';
      mtEmail:    ;
      mtDecimal, mtCurrency:
        TEditCracker(FEdit).Alignment := taRightJustify;
      mtLetters:  ;
      mtNumbers:
        TEditCracker(FEdit).NumbersOnly := True;
    end;

    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetRounding(const Value: Integer);
var
  LVal: Integer;
begin
  LVal := Max(0, Value);
  if FRounding <> LVal then
  begin
    FRounding := LVal;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetStyle(const Value: TFluiEditStyle);
begin
  if FStyle <> Value then
  begin
    FStyle := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.SetText(const Value: string);
begin
  if Assigned(FEdit) then
  begin
    FEdit.Text := Value;
    UpdateLayout;
    Invalidate;
  end;
end;

procedure TFluiEdit4D.UpdateLayout;
var
  LBoxRect: TRect;
  LIconSpaceLeft, LIconSpaceRight: Integer;
  LIconWidth, LMaxIconH: Integer;
  LScale: Single;
  LEditAreaHeight: Integer;
  LTextHeight: Integer;
  LRightBtnX, LBtnSize, LBtnTop: Integer;
  LPadX, LMinH: Integer;
begin
  if (not Assigned(FEdit)) or (not Assigned(FLabel)) or
     (not Assigned(FInnerIcon)) or (not Assigned(FHelperLabel)) then
    Exit;

  // 1. Posiciona Label superior / outline
  FLabel.Visible := FStyle in [fsLabelOnTop, fsOutline];
  if FLabel.Visible then
  begin
    if FLabel.Parent <> Self then
      FLabel.Parent := Self;
    if FStyle = fsOutline then
      FLabel.Left := Max(12, (FRounding div 2) + 8)
    else
      FLabel.Left := 4;
    FLabel.Top := 0;
  end;

  LBoxRect := GetInputBoxRect;
  LEditAreaHeight := LBoxRect.Bottom - LBoxRect.Top;

  // 2. Posiciona Helper Label inferior
  if FHelperLabel.Parent <> Self then
    FHelperLabel.Parent := Self;
  FHelperLabel.Visible := FEnabledHelperText and (FHelperLabel.Caption <> '');
  case FHelperTextAlignment of
    haLeft:   FHelperLabel.Left := 4;
    haCenter: FHelperLabel.Left := (Self.Width - FHelperLabel.Width) div 2;
    haRight:  FHelperLabel.Left := Self.Width - FHelperLabel.Width - 4;
  end;
  FHelperLabel.Top := Self.Height - FHelperLabel.Height;

  // 3. Botoes auxiliares na direita (Senha / Limpar)
  LPadX := Max(10, (FRounding div 2) + 8);
  LRightBtnX := LBoxRect.Right - LPadX;
  LBtnSize := 20;
  LBtnTop := LBoxRect.Top + (LEditAreaHeight - LBtnSize) div 2;
  LIconSpaceLeft := 0;
  LIconSpaceRight := 0;

  if IsPasswordToggleVisible then
  begin
    FPassBtnRect := Rect(LRightBtnX - LBtnSize, LBtnTop, LRightBtnX, LBtnTop + LBtnSize);
    Dec(LRightBtnX, LBtnSize + 4);
    Inc(LIconSpaceRight, LBtnSize + 4);
  end
  else
    FPassBtnRect := Rect(0, 0, 0, 0);

  if IsClearButtonVisible then
  begin
    FClearBtnRect := Rect(LRightBtnX - LBtnSize, LBtnTop, LRightBtnX, LBtnTop + LBtnSize);
    Inc(LIconSpaceRight, LBtnSize + 4);
  end
  else
    FClearBtnRect := Rect(0, 0, 0, 0);

  // 4. Espaco do InnerIcon
  if FInnerIcon.Visible and (FInnerIcon.Picture.Graphic <> nil) and
     (not FInnerIcon.Picture.Graphic.Empty) then
  begin
    LMaxIconH := Max(12, LEditAreaHeight - 12);
    case FInnerIcon.ScaleMode of
      smOriginal:
        LIconWidth := Min(FInnerIcon.Picture.Width, LMaxIconH * 2);
      smStretch:
        LIconWidth := LMaxIconH;
      smProportional:
        begin
          if FInnerIcon.Picture.Height > 0 then
            LScale := LMaxIconH / FInnerIcon.Picture.Height
          else
            LScale := 1.0;
          LIconWidth := Max(8, Round(FInnerIcon.Picture.Width * LScale));
        end;
    else
      LIconWidth := 0;
    end;

    if FInnerIcon.Position = ipLeft then
      Inc(LIconSpaceLeft, LIconWidth + FInnerIcon.Spacing)
    else
      Inc(LIconSpaceRight, LIconWidth + FInnerIcon.Spacing);
  end;

  // 5. Posiciona FEdit centralizado verticalmente dentro da caixa
  LTextHeight := Abs(FEdit.Font.Height);
  if LTextHeight = 0 then
    LTextHeight := 13;
  FEdit.Height := Min(Max(16, LEditAreaHeight - 8), LTextHeight + 4);
  FEdit.Left := LBoxRect.Left + LPadX + LIconSpaceLeft;
  FEdit.Top := LBoxRect.Top + (LEditAreaHeight - FEdit.Height) div 2;
  FEdit.Width := Max(20, (LBoxRect.Right - LBoxRect.Left) - (LPadX * 2) - LIconSpaceLeft - LIconSpaceRight);

  // 6. Altura minima segura
  LMinH := 30;
  if FStyle = fsLabelOnTop then
    Inc(LMinH, FLabel.Height + FLabelSpacing)
  else if FStyle = fsOutline then
    Inc(LMinH, FLabel.Height div 2);

  if FEnabledHelperText or FShowCharCount then
    Inc(LMinH, Max(14, FHelperLabel.Height) + 4);

  if (Height < LMinH) and (not (csLoading in ComponentState)) then
    Height := LMinH;
end;

procedure TFluiEdit4D.Loaded;
begin
  inherited Loaded;
  SyncVisualColors;
  UpdateLayout;
end;

procedure TFluiEdit4D.CMEnabledChanged(var Message: TMessage);
begin
  inherited;
  if Assigned(FEdit) then
    FEdit.Enabled := Enabled;
  if Assigned(FLabel) then
    FLabel.Enabled := Enabled;
  if Assigned(FHelperLabel) then
    FHelperLabel.Enabled := Enabled;
  SyncVisualColors;
  UpdateMotionTimer;
  Invalidate;
end;

procedure TFluiEdit4D.CMFontChanged(var Message: TMessage);
begin
  inherited;
  if Assigned(FEdit) then
    FEdit.Font.Assign(Font);
  UpdateLayout;
  Invalidate;
end;

end.
