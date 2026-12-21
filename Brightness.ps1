param([switch]$Background,[switch]$Preview,[switch]$SelfTest,[switch]$TestUI,[switch]$MigrateLocal)
$entry=$PSCommandPath
$ErrorActionPreference='Stop'
# Some Windows PowerShell hosts report the shell language rather than the display language.
function Get-UserInterfaceLanguage {
    try {
        if(!('LocaleProbe.WindowsUI' -as [type])){
            Add-Type -Namespace LocaleProbe -Name WindowsUI -MemberDefinition '[System.Runtime.InteropServices.DllImport("kernel32.dll")] public static extern ushort GetUserDefaultUILanguage();'
        }
        [Globalization.CultureInfo]::GetCultureInfo([LocaleProbe.WindowsUI]::GetUserDefaultUILanguage()).Name
    } catch { [Globalization.CultureInfo]::CurrentUICulture.Name }
}
$root=Join-Path $env:LOCALAPPDATA 'AdaptiveBrightnessSync'
$config=Join-Path $root 'profiles.json'
$languageFile=Join-Path $root 'language.txt'
$startup=Join-Path ([Environment]::GetFolderPath('Startup')) 'Adaptive Brightness Sync.lnk'
$showFile=Join-Path $root 'show'
$languages=@('en','zh-CN','zh-TW')
$languageNames=@('English','简体中文','繁體中文（臺灣）')
$strings=@{
    Title=@('Adaptive Brightness Sync','自适应亮度同步','自適應亮度同步')
    Language=@('Language','语言','語言')
    PreviewStatus=@('{0} actual={1} panel={2} target={3} enabled={4}','{0} 当前亮度={1} 内屏={2} 目标={3} 同步={4}','{0} 目前亮度={1} 內建螢幕={2} 目標={3} 同步={4}')
    PreviewYes=@('True','开','開')
    PreviewNo=@('False','关','關')
    Refresh=@('Refresh','刷新','重新整理')
    Enabled=@('Sync this display','同步此显示器','同步這部顯示器')
    Locked=@('Fixed brightness','锁定亮度','固定亮度')
    Ratio=@('Ratio (%)','亮度比例 (%)','亮度比例 (%)')
    Offset=@('Offset','亮度偏移','亮度偏移')
    Min=@('Minimum brightness','最低亮度','最低亮度')
    Max=@('Maximum brightness','最高亮度','最高亮度')
    Fixed=@('Fixed brightness value','锁定亮度值','固定亮度值')
    Gamma=@('Curve exponent','曲线指数','曲線指數')
    Threshold=@('Minimum change','最小变化量','最小變動量')
    Backend=@('Control method','控制方式','控制方式')
    Direct=@('Direct DDC/CI','DDC/CI 直连','DDC/CI 直接控制')
    Auto=@('Start at sign-in','登录时启动','登入時啟動')
    Save=@('Save','保存','儲存')
    Pause=@('Pause','暂停','暫停')
    Resume=@('Resume','恢复','繼續')
    Exit=@('Exit','退出','結束')
    Settings=@('Settings','设置','設定')
    NoMonitor=@('No DDC/CI monitor detected.','未检测到 DDC/CI 显示器。','找不到支援 DDC/CI 的顯示器。')
    InvalidRange=@('Minimum brightness exceeds maximum brightness.','最低亮度不能超过最高亮度。','最低亮度不可高於最高亮度。')
    InvalidGamma=@('Enter a curve exponent from 0.20 to 3.00.','请输入 0.20 至 3.00 之间的曲线指数。','請輸入介於 0.20 與 3.00 之間的曲線指數。')
    Waiting=@('Waiting for the laptop display.','正在等待笔记本内置屏幕。','正在等候筆電內建螢幕。')
    Sample=@('Laptop {0}%    →    Preview {1}%','笔记本 {0}%    →    预览 {1}%','筆電 {0}%    →    預覽 {1}%')
    FixedSample=@('Preview {0}%','预览 {0}%','預覽 {0}%')
    Paused=@('Paused','已暂停','已暫停')
    Target=@('Target: {0}','目标：{0}','目標：{0}')
    Idle=@('Enable sync and save, or check the display connection.','请启用同步并保存，或检查显示器连接。','請啟用同步並儲存，或檢查顯示器連線。')
    SyncError=@('Unable to sync brightness: {0}','无法同步亮度：{0}','無法同步亮度：{0}')
    SaveError=@('Unable to save settings: {0}','无法保存设置：{0}','無法儲存設定：{0}')
    LanguageError=@('Unable to save the display language: {0}','无法保存界面语言：{0}','無法儲存介面語言：{0}')
    StartTwinkle=@('Start Twinkle Tray first.','请先启动 Twinkle Tray。','請先啟動 Twinkle Tray。')
    TwinkleTimeout=@('Twinkle Tray timed out.','Twinkle Tray 响应超时。','等候 Twinkle Tray 回應逾時。')
    TwinkleFailed=@('Twinkle Tray command failed.','Twinkle Tray 命令执行失败。','Twinkle Tray 命令執行失敗。')
    TwinkleNoOutput=@('No output from Twinkle Tray.','Twinkle Tray 未返回输出。','Twinkle Tray 沒有傳回輸出。')
    DdcError=@('DDC/CI write failed. Check the monitor and cable.','DDC/CI 写入失败。请检查显示器和线缆。','DDC/CI 寫入失敗。請檢查顯示器及連接線。')
    ProfilesExist=@('Profiles already exist.','已存在亮度配置。','已有亮度設定檔。')
    OneMonitor=@('Expected one DDC/CI display.','需要且只能连接一台 DDC/CI 显示器。','請只連接一部支援 DDC/CI 的顯示器。')
    UITest=@('Displays: {0}. {1} {2}','检测到 {0} 台显示器。{1} {2}','找到 {0} 部顯示器。{1} {2}')
}
function Read-Language($path,$culture){
    try{
        if([IO.File]::Exists($path)){
            $saved=[IO.File]::ReadAllText($path).Trim()
            if($languages -ccontains $saved){return $saved}
        }
    }catch [IO.IOException], [UnauthorizedAccessException]{}
    if($culture -match '^zh-(TW|HK|MO|Hant|CHT)(-|$)'){return 'zh-TW'}
    if($culture -match '^zh(-|$)'){return 'zh-CN'}
    'en'
}
function Write-Language($path,$value){
    if($languages -cnotcontains $value){throw [ArgumentOutOfRangeException]::new('value')}
    $temp="$path.tmp"
    try{
        [IO.File]::WriteAllText($temp,$value)
        Move-Item -LiteralPath $temp -Destination $path -Force
    }finally{
        if([IO.File]::Exists($temp)){[IO.File]::Delete($temp)}
    }
}
$language='en'
function L($key,[object[]]$values=@()){
    $text=$strings[$key][[Array]::IndexOf($languages,$language)]
    if($values.Count){return ($text -f $values)}
    $text
}
function Localized-Error($key){
    $exception=[InvalidOperationException]::new((L $key))
    $exception.Data['TranslationKey']=$key
    $exception
}
function Error-Text($exception){
    $detail=$exception.GetBaseException()
    $key=$detail.Data['TranslationKey']
    if($key){return (L $key)}
    $detail.Message
}
function Initialize-Direct {
 if ('DesktopDdc' -as [type]){return}
 Add-Type @"
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
public static class DesktopDdc {
 [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)] struct Info {
   public int size;public int x,y,r,b,wx,wy,wr,wb,flags;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string device;
 }
 [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)] struct Device {
   public int size;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=32)] public string name;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string model;
   public int flags;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string id;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string key;
 }
 [StructLayout(LayoutKind.Sequential,CharSet=CharSet.Unicode)] struct Physical {
   public IntPtr handle;
   [MarshalAs(UnmanagedType.ByValTStr,SizeConst=128)] public string caption;
 }
 public sealed class Display { public string ID,Name; public int Level,Raw,Max; }
 delegate bool Callback(IntPtr m,IntPtr dc,IntPtr rect,IntPtr p);
 [DllImport("user32.dll")]static extern bool EnumDisplayMonitors(IntPtr a,IntPtr b,Callback callback,IntPtr d);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern bool GetMonitorInfo(IntPtr m,ref Info info);
 [DllImport("user32.dll",CharSet=CharSet.Unicode)]static extern bool EnumDisplayDevices(string name,uint index,ref Device device,uint flags);
 [DllImport("dxva2.dll")]static extern bool GetNumberOfPhysicalMonitorsFromHMONITOR(IntPtr m,out uint count);
 [DllImport("dxva2.dll")]static extern bool GetPhysicalMonitorsFromHMONITOR(IntPtr m,uint count,[Out] Physical[] data);
 [DllImport("dxva2.dll")]static extern bool DestroyPhysicalMonitors(uint count,Physical[] data);
 [DllImport("dxva2.dll")]static extern bool GetVCPFeatureAndVCPFeatureReply(IntPtr h,byte code,IntPtr type,out uint current,out uint max);
 [DllImport("dxva2.dll")]static extern bool SetVCPFeature(IntPtr h,byte code,uint value);
 public static Display[] Query(string target,int value,bool raw){
   var result=new List<Display>();bool written=false;
   EnumDisplayMonitors(IntPtr.Zero,IntPtr.Zero,delegate(IntPtr m,IntPtr dc,IntPtr rect,IntPtr user){
     var info=new Info();info.size=Marshal.SizeOf(info);
     uint count;
     if(!GetMonitorInfo(m,ref info)||!GetNumberOfPhysicalMonitorsFromHMONITOR(m,out count)||count!=1)return true;
     var dev=new Device();dev.size=Marshal.SizeOf(dev);
     if(!EnumDisplayDevices(info.device,0,ref dev,1))return true;
     var parts=(dev.id??"").Split('#');
     if(parts.Length<4||String.IsNullOrEmpty(parts[2]))return true;
     string id=parts[2].ToUpperInvariant();
     if(!String.IsNullOrEmpty(target)&&!String.Equals(id,target,StringComparison.OrdinalIgnoreCase))return true;
     Physical[] data=new Physical[count];
     if(!GetPhysicalMonitorsFromHMONITOR(m,count,data))return true;
     try{
       uint level,max;
       if(!GetVCPFeatureAndVCPFeatureReply(data[0].handle,0x10,IntPtr.Zero,out level,out max)||max==0||max>65535||level>max)return true;
       if(!String.IsNullOrEmpty(target)){
         int n=raw?value:(int)Math.Round(value*max/100.0,MidpointRounding.AwayFromZero);
         if(n>=0&&n<=max&&SetVCPFeature(data[0].handle,0x10,(uint)n))written=true;
         return false;
       }
       result.Add(new Display{ID=id,Name=parts[1]+" · "+dev.model,Raw=(int)level,Max=(int)max,Level=(int)Math.Round(100.0*level/max,MidpointRounding.AwayFromZero)});
     }finally{DestroyPhysicalMonitors(count,data);}
     return true;
   },IntPtr.Zero);
   if(!String.IsNullOrEmpty(target)&&!written)throw new InvalidOperationException("DDC/CI write failed. Check the monitor and cable.");
   return result.ToArray();
 }
}
"@
}
function Get-Displays {
 if($script:driver -eq 'Twinkle'){Read-Monitors (Invoke-Tray '--List')}
 else{Initialize-Direct;[DesktopDdc]::Query('',0,$false)}
}
function Set-Level($m,$value) {
 if($script:driver -eq 'Twinkle'){[void](Invoke-Tray ('--MonitorID="{0}" --Set={1}' -f $m.ID,$value))}
 else{
     try{[void][DesktopDdc]::Query($m.ID,$value,$false)}
     catch{
         if($_.Exception.GetBaseException().Message -eq $strings.DdcError[0]){throw (Localized-Error DdcError)}
         throw
     }
 }
}

$driverFile=Join-Path $root 'driver.txt'
function Get-Target($inputLevel,$p){
    if($p.Min -gt $p.Max){throw (Localized-Error InvalidRange)}
    $g=if($null -eq $p.Gamma){1.0}else{[double]$p.Gamma}
    if($g -lt 0.2 -or $g -gt 3){throw (Localized-Error InvalidGamma)}
    $inputLevel=100.0*[Math]::Pow([Math]::Max(0.0,[Math]::Min(1.0,$inputLevel/100.0)),$g)
    $n=if($p.Lock){$p.Fixed}else{[Math]::Round($inputLevel*$p.Ratio/100.0+$p.Offset,[MidpointRounding]::AwayFromZero)}
    [int][Math]::Max([double]$p.Min,[Math]::Min([double]$p.Max,[double]$n))
}
function Read-Monitors($raw){
    $plain=$raw -replace '\x1B\[[0-?]*[ -/]*[@-~]', ''
    foreach($m in [regex]::Matches($plain,'(?im)^MonitorID:[ \t]*([^\r\n]+)\r?\nName:[ \t]*([^\r\n]+)\r?\nBrightness:[ \t]*(\d+)[ \t]*\r?\nType:[ \t]*ddcci[ \t]*\r?$')){
        $id=$m.Groups[1].Value.Trim()
        if($id -match '^[A-Za-z0-9&_.-]+$'){
            [pscustomobject]@{ID=$id;Name=$m.Groups[2].Value.Trim();Level=[int]$m.Groups[3].Value}
        }
    }
}
function Invoke-Tray($argsText){
    if(!$trayPath -or !(Get-Process 'Twinkle Tray' -ErrorAction SilentlyContinue)){throw (Localized-Error StartTwinkle)}
    $psi=[Diagnostics.ProcessStartInfo]::new($trayPath,$argsText)
    $psi.CreateNoWindow=$true
    $psi.UseShellExecute=$false
    $psi.RedirectStandardOutput=$true
    $psi.RedirectStandardError=$true
    $psi.StandardOutputEncoding=[Text.Encoding]::UTF8
    $proc=[Diagnostics.Process]::Start($psi)
    try{
        $out=$proc.StandardOutput.ReadToEndAsync()
        $err=$proc.StandardError.ReadToEndAsync()
        if(!$proc.WaitForExit(5000)){$proc.Kill();throw (Localized-Error TwinkleTimeout)}
        if($proc.ExitCode -ne 0){throw (Localized-Error TwinkleFailed)}
        if(!$out.Wait(2000)){throw (Localized-Error TwinkleNoOutput)}
        $out.Result
    }finally{$proc.Dispose()}
}
function Panel-Level {
    $panel=Get-CimInstance -Namespace root/wmi -ClassName WmiMonitorBrightness -OperationTimeoutSec 4 | Where-Object Active | Select-Object -First 1
    if($panel){return [int]$panel.CurrentBrightness}
}
function Default-Profile($id){
    [pscustomobject]@{ID=$id;Enabled=$false;Ratio=75;Offset=0;Min=0;Max=100;Lock=$false;Fixed=40;Threshold=1;Gamma=1.0}
}
if($SelfTest){
    $p=Default-Profile 'test'
    if((Get-Target 70 $p) -ne 53){throw 'rounding'}
    $p.Gamma=2.0
    if((Get-Target 50 $p) -ne 19){throw 'curve'}
    $p.Gamma=0.5
    if((Get-Target 25 $p) -ne 38){throw 'square root'}
    $p.Gamma=1.0
    $p.Min=15;$p.Max=60;$p.Offset=-5
    if((Get-Target 0 $p) -ne 15 -or (Get-Target 100 $p) -ne 60 -or (Get-Target 40 $p) -ne 25){throw 'bounds'}
    $p.Lock=$true;$p.Fixed=90
    if((Get-Target 1 $p) -ne 60){throw 'lock'}
    $p.Fixed=30
    if((Get-Target 100 $p) -ne 30){throw 'fixed'}
    $p.Min=70;$caught=$false
    try{Get-Target 1 $p}catch{$caught=$true}
    if(!$caught){throw 'invalid range'}
    if(@(Read-Monitors ("MonitorID: SAMPLE"+[Environment]::NewLine+"Name: Test"+[Environment]::NewLine+"Brightness: 42"+[Environment]::NewLine+"Type: ddcci")).Count -ne 1){throw 'parse'}
    foreach($row in $strings.GetEnumerator()){
        if($row.Value.Count -ne $languages.Count -or @($row.Value | Where-Object {[string]::IsNullOrWhiteSpace($_)}).Count){throw "Incomplete localization: $($row.Key)"}
        $placeholders=[regex]::Matches($row.Value[0],'\{\d+\}').Value -join ','
        foreach($text in $row.Value){
            if(([regex]::Matches($text,'\{\d+\}').Value -join ',') -ne $placeholders){throw "Invalid placeholders: $($row.Key)"}
        }
    }
    $testRoot=Join-Path ([IO.Path]::GetTempPath()) ('adaptive-brightness-test-' + [guid]::NewGuid())
    [void][IO.Directory]::CreateDirectory($testRoot)
    try{
        $testLanguage=Join-Path $testRoot 'language.txt'
        if((Read-Language $testLanguage 'ja-JP') -ne 'en' -or (Read-Language $testLanguage 'zh-Hant-HK') -ne 'zh-TW' -or (Read-Language $testLanguage 'zh-CN') -ne 'zh-CN'){throw 'Language fallback'}
        $profileFixture=Join-Path $testRoot 'profiles.json'
        [IO.File]::WriteAllText($profileFixture,'[{"ID":"fixture"}]')
        foreach($code in $languages){
            Write-Language $testLanguage $code
            $language=Read-Language $testLanguage 'ja-JP'
            if($language -cne $code){throw 'Language persistence'}
            $sampleText=L Sample @(25,30)
            if($sampleText -notmatch '25%.*30%'){throw 'Localized sample'}
            if((L Language) -cne $strings.Language[[Array]::IndexOf($languages,$code)]){throw 'Language selection'}
        }
        if([IO.File]::ReadAllText($profileFixture) -cne '[{"ID":"fixture"}]'){throw 'Profile modified during language save'}
        [IO.File]::WriteAllText($testLanguage,'invalid')
        if((Read-Language $testLanguage 'zh-TW') -ne 'zh-TW'){throw 'Invalid preference fallback'}
    }finally{
        [IO.Directory]::Delete($testRoot,$true)
    }
    'PASS: curve, rounding, bounds, offset, fixed mode, invalid range, monitor parser, translations, language persistence and fallback'
    exit
}
New-Item -ItemType Directory -Force $root | Out-Null
$language=Read-Language $languageFile (Get-UserInterfaceLanguage)
$trayPath=@("$env:LOCALAPPDATA\Programs\twinkle-tray\Twinkle Tray.exe","$env:ProgramFiles\Twinkle Tray\Twinkle Tray.exe",$env:TWINKLE_TRAY_PATH) | Where-Object {$_ -and (Test-Path -LiteralPath $_)} | Select-Object -First 1
$driver=if((Test-Path $driverFile) -and (Get-Content $driverFile -First 1) -eq 'Twinkle'){'Twinkle'}else{'Direct'}
$savedDriver=$driver
$profiles=@{}
if(Test-Path $config){
    foreach($p in (Get-Content -LiteralPath $config -Raw -Encoding UTF8 | ConvertFrom-Json)){if($null -eq $p.Gamma){$p|Add-Member NoteProperty Gamma 1.0};$profiles[$p.ID]=$p}
}
function Profile($id){if(!$profiles.ContainsKey($id)){$profiles[$id]=Default-Profile $id};$profiles[$id]}
if($MigrateLocal){
    if(Test-Path $config){throw (L ProfilesExist)}
    $monitors=@(Get-Displays)
    if($monitors.Count -ne 1){throw (L OneMonitor)}
    $p=Profile $monitors[0].ID
    $p.Enabled=$true
    $p.Min=[Math]::Min(10,$monitors[0].Level)
    ConvertTo-Json -InputObject @($p) | Set-Content $config -Encoding UTF8
    exit
}
if($Preview){
    $level=Panel-Level
    foreach($m in (Get-Displays)){
        $p=Profile $m.ID
        $on=if($p.Enabled){L PreviewYes}else{L PreviewNo}
        L PreviewStatus @($m.Name,$m.Level,$level,(Get-Target $level $p),$on)
    }
    exit
}
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
$created=$false
$mutex=[Threading.Mutex]::new($true,'Local\AdaptiveBrightnessSyncUI',[ref]$created)

if(!$created -and !$TestUI){
    if(!$Background){[IO.File]::WriteAllText($showFile,'show')}
    $mutex.Dispose()
    exit
}
$form=New-Object Windows.Forms.Form
$form.ClientSize=[Drawing.Size]::new(480,660)
$form.StartPosition='CenterScreen'
$form.FormBorderStyle='FixedDialog'
$form.MaximizeBox=$false
$form.AutoScaleDimensions=[Drawing.SizeF]::new(96,96)
$form.AutoScaleMode='Dpi'
$form.Font=[Drawing.Font]::new('Segoe UI',10)
function Widget($type,$label,$x,$y,$w,$h=30){
    $c=New-Object "Windows.Forms.$type"
    $c.Text=$label
    $c.SetBounds($x,$y,$w,$h)
    $form.Controls.Add($c)
    $c
}
$combo=Widget ComboBox '' 18 18 318
$combo.DropDownStyle='DropDownList'
$labels=@{}
$refresh=$labels.Refresh=Widget Button '' 342 16 120
$enabled=$labels.Enabled=Widget CheckBox '' 18 54 265
$locked=$labels.Locked=Widget CheckBox '' 285 54 175
$inputs=@{}
$i=0
foreach($field in @(
    @('Ratio',0,300),
    @('Offset',-100,100),
    @('Min',0,100),
    @('Max',0,100),
    @('Fixed',0,100),
    @('Gamma',0,3),
    @('Threshold',1,20)
)){
    $y=94+$i*40
    $labels[$field[0]]=Widget Label '' 20 ($y+4) 310
    $n=Widget NumericUpDown '' 342 $y 116
    $n.Minimum=$field[1];$n.Maximum=$field[2]
    if($field[0] -eq 'Gamma'){$n.DecimalPlaces=2;$n.Increment=0.05;$n.Minimum=0.2;$n.Value=1}
    $inputs[$field[0]]=$n
    $i++
}
$labels.Backend=Widget Label '' 20 377 218
$backend=Widget ComboBox '' 239 373 220
$backend.DropDownStyle='DropDownList'
[void]$backend.Items.AddRange([object[]]@((L Direct),'Twinkle Tray'))
$backend.SelectedIndex=[int]($driver -eq 'Twinkle')
$labels.Language=Widget Label '' 20 415 218
$languagePicker=Widget ComboBox '' 239 411 220
$languagePicker.DropDownStyle='DropDownList'
[void]$languagePicker.Items.AddRange([object[]]$languageNames)
$languagePicker.SelectedIndex=[Array]::IndexOf($languages,$language)
$auto=$labels.Auto=Widget CheckBox '' 18 448 420
$auto.Checked=Test-Path $startup
$sample=Widget Label '' 18 484 450 42
$status=Widget Label '' 18 528 450 54
$apply=$labels.Save=Widget Button '' 18 591 132 40
$pause=Widget Button '' 160 591 145 40
$quit=$labels.Exit=Widget Button '' 315 591 145 40
$state=@{Displays=@();Level=$null;Paused=$false;Reading=$false;Exit=$false;Last=$null;Next=[datetime]::MinValue;Busy=$false;Localizing=$false;Targets=@();SyncError=$null}
function Selected {
    if($combo.SelectedIndex -ge 0){$state.Displays[$combo.SelectedIndex]}
}
function Draft {
    $m=Selected
    if(!$m){return}
    $p=Default-Profile $m.ID
    $p.Enabled=$enabled.Checked
    $p.Lock=$locked.Checked
    foreach($k in $inputs.Keys){$p.$k=if($k -eq 'Gamma'){[double]$inputs[$k].Value}else{[int]$inputs[$k].Value}}
    $p
}
function Show-Calculation {
    if($state.Reading){return}
    $inputs.Fixed.Enabled=$locked.Checked
    $inputs.Gamma.Enabled=$inputs.Offset.Enabled=$inputs.Ratio.Enabled=!$locked.Checked
    $p=Draft
    if(!$p){$sample.Text=L NoMonitor;return}
    if($p.Min -gt $p.Max){$sample.Text=L InvalidRange;return}
    if($null -eq $state.Level -and !$p.Lock){$sample.Text=L Waiting;return}
    $target=Get-Target $state.Level $p
    $sample.Text=if($null -eq $state.Level){L FixedSample @($target)}else{L Sample @($state.Level,$target)}
}
function Show-Status {
    $status.Text=if($state.SyncError){L SyncError @((Error-Text $state.SyncError))}
    elseif($state.Paused){L Paused}
    elseif($state.Targets.Count){L Target @(($state.Targets -join ', '))}
    else{L Idle}
}
function Show-PauseAction {
    $pause.Text=if($state.Paused){L Resume}else{L Pause}
    $menuPause.Text=$pause.Text
}
function Update-Language {
    $form.Text=$notify.Text=L Title
    foreach($key in $labels.Keys){$labels[$key].Text=L $key}
    $menuSettings.Text=L Settings
    $menuExit.Text=L Exit
    $languagePicker.AccessibleName=$labels.Language.Text
    $backend.AccessibleName=$labels.Backend.Text
    $directLabel=L Direct
    if($backend.Items[0] -cne $directLabel){
        $selectedBackend=$backend.SelectedIndex
        $backend.Items[0]=$directLabel
        $backend.SelectedIndex=$selectedBackend
    }
    Show-PauseAction
    Show-Calculation
    Show-Status
}
function Load-Profile {
    $m=Selected
    if(!$m){return}
    $state.Reading=$true
    $p=Profile $m.ID
    $enabled.Checked=$p.Enabled;$locked.Checked=$p.Lock
    foreach($k in $inputs.Keys){$inputs[$k].Value=$p.$k}
    $state.Reading=$false
    Show-Calculation
}
function Tick-Sync {
    if($state.Busy){return}
    $state.Busy=$true
    try{
        $state.Level=Panel-Level
        Show-Calculation
        if($state.Next -gt [datetime]::UtcNow -and $state.Level -eq $state.Last){return}
        $state.Last=$state.Level
        $state.Next=[datetime]::UtcNow.AddSeconds(15)
        $list=@(Get-Displays)
        $old=(Selected).ID
        if(($state.Displays.ID -join ',') -ne ($list.ID -join ',')){
            $combo.Items.Clear()
            $state.Displays=$list
            $idx=0
            foreach($m in $list){
                $j=$combo.Items.Add("$($m.Name)   [$($combo.Items.Count+1)]")
                if($m.ID -eq $old){$idx=$j}
            }
            if($list.Count){$combo.SelectedIndex=$idx}
        }else{$state.Displays=$list}
        Show-Calculation
        $messages=@()
        foreach($m in $list){
            $p=Profile $m.ID
            if(!$p.Enabled -or $state.Paused -or $TestUI -or ($driver -ne $savedDriver)){continue}
            if(!$p.Lock -and $null -eq $state.Level){continue}
            $dest=Get-Target $state.Level $p
            $diff=[Math]::Abs($m.Level-$dest)
            if($diff -and ($p.Lock -or $diff -ge $p.Threshold -or $m.Level -lt $p.Min -or $m.Level -gt $p.Max)){
                Set-Level $m $dest
            }
            $messages+="$($m.Name) $dest%"
        }
        $state.Targets=$messages
        $state.SyncError=$null
        Show-Status
    }catch{$state.SyncError=$_.Exception;Show-Status}
    finally{$state.Busy=$false}
}
function Set-Login {
    if($auto.Checked){
        $lnk=(New-Object -ComObject WScript.Shell).CreateShortcut($startup)
        $lnk.TargetPath="$PSHOME\powershell.exe"
        $lnk.Arguments='-STA -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "'+$PSCommandPath+'" -Background'
        $lnk.WorkingDirectory=$PSScriptRoot
        $lnk.Save()
    }elseif(Test-Path $startup){
        $lnk=(New-Object -ComObject WScript.Shell).CreateShortcut($startup)
        if($lnk.Arguments.Contains($entry)){Remove-Item -LiteralPath $startup}
    }
}
$apply.Add_Click({
    try{
        $p=Draft
        if($p -and $p.Min -gt $p.Max){throw (Localized-Error InvalidRange)}
        if($p){$profiles[$p.ID]=$p}
        if($profiles.Count){
            ConvertTo-Json -InputObject @($profiles.Values) | Set-Content "$config.tmp" -Encoding UTF8
            Move-Item -LiteralPath "$config.tmp" -Destination $config -Force
        }
        Set-Login
        $script:savedDriver=$script:driver
        [IO.File]::WriteAllText($driverFile,$script:driver)
        $state.Next=[datetime]::MinValue
        Tick-Sync
    }catch{[void][Windows.Forms.MessageBox]::Show((L SaveError @((Error-Text $_.Exception))),(L Title))}
})
function Show-Panel {$form.Show();$form.WindowState='Normal';[void]$form.Activate()}
function Toggle-Pause {
    $state.Paused=!$state.Paused
    Show-PauseAction
    $state.Next=[datetime]::MinValue
    Tick-Sync
}
$notify=New-Object Windows.Forms.NotifyIcon
$notify.Icon=[Drawing.SystemIcons]::Application
$notify.ContextMenuStrip=New-Object Windows.Forms.ContextMenuStrip
$menuSettings=$notify.ContextMenuStrip.Items.Add((L Settings),$null,{Show-Panel})
$menuPause=$notify.ContextMenuStrip.Items.Add((L Pause),$null,{Toggle-Pause})
$menuExit=$notify.ContextMenuStrip.Items.Add((L Exit),$null,{$state.Exit=$true;$form.Close();[Windows.Forms.Application]::ExitThread()})
$notify.Add_DoubleClick({Show-Panel})
$pause.Add_Click({Toggle-Pause})
$quit.Add_Click({$state.Exit=$true;$form.Close();[Windows.Forms.Application]::ExitThread()})
$form.Add_FormClosing({param($sender,$e) if(!$state.Exit -and $e.CloseReason -eq 'UserClosing'){$e.Cancel=$true;$form.Hide()}})
$combo.Add_SelectedIndexChanged({Load-Profile})
$locked.Add_CheckedChanged({Show-Calculation})
foreach($n in $inputs.Values){$n.Add_ValueChanged({Show-Calculation})}
$backend.Add_SelectedIndexChanged({
    if($state.Localizing){return}
    $script:driver=if($backend.SelectedIndex -eq 1){'Twinkle'}else{'Direct'}
    $state.Displays=@();$combo.Items.Clear()
    $state.Next=[datetime]::MinValue;Tick-Sync
})
$languagePicker.Add_SelectedIndexChanged({
    if($state.Localizing -or $languagePicker.SelectedIndex -lt 0){return}
    $state.Localizing=$true
    try{
        $choice=$languages[$languagePicker.SelectedIndex]
        try{Write-Language $languageFile $choice}
        catch{
            $languagePicker.SelectedIndex=[Array]::IndexOf($languages,$language)
            [void][Windows.Forms.MessageBox]::Show((L LanguageError @((Error-Text $_.Exception))),(L Title))
            return
        }
        $script:language=$choice
        Update-Language
    }finally{$state.Localizing=$false}
})
$refresh.Add_Click({$state.Next=[datetime]::MinValue;Tick-Sync})
$timer=New-Object Windows.Forms.Timer
$timer.Interval=3000
$timer.Add_Tick({
    if(Test-Path $showFile){Remove-Item -LiteralPath $showFile;Show-Panel}
    Tick-Sync
})
try{
    Update-Language
    Tick-Sync
    if($TestUI){
        L UITest @($combo.Items.Count,$sample.Text,$status.Text)
        if(!$combo.Items.Count){throw (L NoMonitor)}
    }else{
        $notify.Visible=$true
        if(!$Background){Show-Panel}
        $timer.Start()
        [Windows.Forms.Application]::Run()
    }
}finally{
    $timer.Dispose();$notify.Dispose();$form.Dispose()
    if($created){$mutex.ReleaseMutex()}
    $mutex.Dispose()
}
