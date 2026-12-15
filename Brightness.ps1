param([switch]$Background,[switch]$Preview,[switch]$SelfTest,[switch]$TestUI,[switch]$MigrateLocal)
$entry=$PSCommandPath
$ErrorActionPreference='Stop'
$root=Join-Path $env:LOCALAPPDATA 'AdaptiveBrightnessSync'
$config=Join-Path $root 'profiles.json'
$startup=Join-Path ([Environment]::GetFolderPath('Startup')) 'Adaptive Brightness Sync.lnk'
$showFile=Join-Path $root 'show'
$trayPath=@("$env:LOCALAPPDATA\Programs\twinkle-tray\Twinkle Tray.exe","$env:ProgramFiles\Twinkle Tray\Twinkle Tray.exe",$env:TWINKLE_TRAY_PATH) | Where-Object {$_ -and (Test-Path -LiteralPath $_)} | Select-Object -First 1
function Get-Target($inputLevel,$p){
    if($p.Min -gt $p.Max){throw 'Minimum exceeds maximum.'}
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
    if(!$trayPath -or !(Get-Process 'Twinkle Tray' -ErrorAction SilentlyContinue)){throw 'Start Twinkle Tray first.'}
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
        if(!$proc.WaitForExit(5000)){$proc.Kill();throw 'Twinkle Tray timed out.'}
        if($proc.ExitCode -ne 0){throw 'Twinkle Tray command failed.'}
        if(!$out.Wait(2000)){throw 'No output from Twinkle Tray.'}
        $out.Result
    }finally{$proc.Dispose()}
}
function Panel-Level {
    $panel=Get-CimInstance -Namespace root/wmi -ClassName WmiMonitorBrightness -OperationTimeoutSec 4 | Where-Object Active | Select-Object -First 1
    if($panel){return [int]$panel.CurrentBrightness}
}
function Default-Profile($id){
    [pscustomobject]@{ID=$id;Enabled=$false;Ratio=75;Offset=0;Min=0;Max=100;Lock=$false;Fixed=40;Threshold=1}
}
if($SelfTest){
    $p=Default-Profile 'test'
    if((Get-Target 70 $p) -ne 53){throw 'rounding'}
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
    'PASS: rounding, bounds, offset, fixed mode, invalid range, monitor parser'
    exit
}
New-Item -ItemType Directory -Force $root | Out-Null
$profiles=@{}
if(Test-Path $config){
    foreach($p in (Get-Content -LiteralPath $config -Raw -Encoding UTF8 | ConvertFrom-Json)){$profiles[$p.ID]=$p}
}
function Profile($id){if(!$profiles.ContainsKey($id)){$profiles[$id]=Default-Profile $id};$profiles[$id]}
if($MigrateLocal){
    if(Test-Path $config){throw 'Profiles already exist.'}
    $monitors=@(Read-Monitors (Invoke-Tray '--List'))
    if($monitors.Count -ne 1){throw 'Expected one DDC/CI display.'}
    $p=Profile $monitors[0].ID
    $p.Enabled=$true
    $p.Min=[Math]::Min(10,$monitors[0].Level)
    ConvertTo-Json -InputObject @($p) | Set-Content $config -Encoding UTF8
    exit
}
if($Preview){
    $level=Panel-Level
    foreach($m in (Read-Monitors (Invoke-Tray '--List'))){
        $p=Profile $m.ID
        "$($m.Name) actual=$($m.Level) panel=$level target=$(Get-Target $level $p) enabled=$($p.Enabled)"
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
$form.Text='Adaptive Brightness Sync'
$form.ClientSize=[Drawing.Size]::new(480,535)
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
$refresh=Widget Button 'Refresh 刷新' 342 16 120
$enabled=Widget CheckBox 'Sync this display  同步此屏幕' 18 54 290
$locked=Widget CheckBox 'Fixed  锁定亮度' 308 54 160
$inputs=@{}
$i=0
foreach($field in @(
    @('Ratio','Ratio (%)  亮度比例',0,300),
    @('Offset','Offset  亮度偏移',-100,100),
    @('Min','Minimum  最低亮度',0,100),
    @('Max','Maximum  最高亮度',0,100),
    @('Fixed','Fixed brightness  锁定值',0,100),
    @('Threshold','Minimum change  最小变化量',1,20)
)){
    $y=94+$i*40
    [void](Widget Label $field[1] 20 ($y+4) 310)
    $n=Widget NumericUpDown '' 342 $y 116
    $n.Minimum=$field[2];$n.Maximum=$field[3]
    $inputs[$field[0]]=$n
    $i++
}
$auto=Widget CheckBox 'Start at sign-in  登录时启动' 18 330 420
$auto.Checked=Test-Path $startup
$sample=Widget Label '' 18 366 450 42
$status=Widget Label '' 18 410 450 54
$apply=Widget Button 'Save  保存' 18 473 132 40
$pause=Widget Button 'Pause  暂停' 160 473 145 40
$quit=Widget Button 'Exit  退出' 315 473 145 40
$state=@{Displays=@();Level=$null;Paused=$false;Reading=$false;Exit=$false;Last=$null;Next=[datetime]::MinValue;Busy=$false}
function Selected {
    if($combo.SelectedIndex -ge 0){$state.Displays[$combo.SelectedIndex]}
}
function Draft {
    $m=Selected
    if(!$m){return}
    $p=Default-Profile $m.ID
    $p.Enabled=$enabled.Checked
    $p.Lock=$locked.Checked
    foreach($k in $inputs.Keys){$p.$k=[int]$inputs[$k].Value}
    $p
}
function Show-Calculation {
    if($state.Reading){return}
    $inputs.Fixed.Enabled=$locked.Checked
    $inputs.Offset.Enabled=$inputs.Ratio.Enabled=!$locked.Checked
    $p=Draft
    if(!$p){$sample.Text='No DDC/CI monitor  未找到外接屏幕';return}
    if($p.Min -gt $p.Max){$sample.Text='Minimum > maximum  最低值不能超过最高值';return}
    if($null -eq $state.Level -and !$p.Lock){$sample.Text='Waiting for laptop panel  等待内置屏幕';return}
    $sample.Text="Laptop 笔记本 $($state.Level)%    →    Preview 预览 $(Get-Target $state.Level $p)%"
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
        $list=@(Read-Monitors (Invoke-Tray '--List'))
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
            if(!$p.Enabled -or $state.Paused -or $TestUI){continue}
            if(!$p.Lock -and $null -eq $state.Level){continue}
            $dest=Get-Target $state.Level $p
            $diff=[Math]::Abs($m.Level-$dest)
            if($diff -and ($p.Lock -or $diff -ge $p.Threshold -or $m.Level -lt $p.Min -or $m.Level -gt $p.Max)){
                [void](Invoke-Tray ('--MonitorID="{0}" --Set={1}' -f $m.ID,$dest))
            }
            $messages+="$($m.Name) $dest%"
        }
        $status.Text=if($state.Paused){'Paused  已暂停'}elseif($messages.Count){'Target 目标  '+($messages -join ', ')}else{'Idle  请启用同步并保存，或检查屏幕连接'}
    }catch{$status.Text=$_.Exception.Message}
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
        if($p -and $p.Min -gt $p.Max){throw 'Minimum exceeds maximum.'}
        if($p){$profiles[$p.ID]=$p}
        if($profiles.Count){
            ConvertTo-Json -InputObject @($profiles.Values) | Set-Content "$config.tmp" -Encoding UTF8
            Move-Item -LiteralPath "$config.tmp" -Destination $config -Force
        }
        Set-Login
        $state.Next=[datetime]::MinValue
        Tick-Sync
    }catch{[void][Windows.Forms.MessageBox]::Show($_.Exception.Message)}
})
function Show-Panel {$form.Show();$form.WindowState='Normal';[void]$form.Activate()}
function Toggle-Pause {
    $state.Paused=!$state.Paused
    $pause.Text=if($state.Paused){'Resume  恢复'}else{'Pause  暂停'}
    $state.Next=[datetime]::MinValue
    Tick-Sync
}
$notify=New-Object Windows.Forms.NotifyIcon
$notify.Icon=[Drawing.SystemIcons]::Application
$notify.Text='Adaptive Brightness Sync'
$notify.ContextMenuStrip=New-Object Windows.Forms.ContextMenuStrip
[void]$notify.ContextMenuStrip.Items.Add('Settings  设置',$null,{Show-Panel})
[void]$notify.ContextMenuStrip.Items.Add('Pause / Resume  暂停或恢复',$null,{Toggle-Pause})
[void]$notify.ContextMenuStrip.Items.Add('Exit  退出',$null,{$state.Exit=$true;$form.Close();[Windows.Forms.Application]::ExitThread()})
$notify.Add_DoubleClick({Show-Panel})
$pause.Add_Click({Toggle-Pause})
$quit.Add_Click({$state.Exit=$true;$form.Close();[Windows.Forms.Application]::ExitThread()})
$form.Add_FormClosing({param($sender,$e) if(!$state.Exit -and $e.CloseReason -eq 'UserClosing'){$e.Cancel=$true;$form.Hide()}})
$combo.Add_SelectedIndexChanged({Load-Profile})
$locked.Add_CheckedChanged({Show-Calculation})
foreach($n in $inputs.Values){$n.Add_ValueChanged({Show-Calculation})}
$refresh.Add_Click({$state.Next=[datetime]::MinValue;Tick-Sync})
$timer=New-Object Windows.Forms.Timer
$timer.Interval=3000
$timer.Add_Tick({
    if(Test-Path $showFile){Remove-Item -LiteralPath $showFile;Show-Panel}
    Tick-Sync
})
try{
    Tick-Sync
    if($TestUI){
        "$($combo.Items.Count) displays. $($sample.Text) $($status.Text)"
        if(!$combo.Items.Count){throw 'No monitor detected'}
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


