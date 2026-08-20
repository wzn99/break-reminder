# 编译 休息提醒.exe（托盘应用，每小时 00/20/40 分提醒），并创建开机自启快捷方式
$code = @'
using System;
using System.Drawing;
using System.Reflection;
using System.Windows.Forms;

[assembly: AssemblyTitle("休息提醒")]
[assembly: AssemblyProduct("休息提醒")]
[assembly: AssemblyVersion("1.0.0.0")]
[assembly: AssemblyFileVersion("1.0.0.0")]

namespace BreakReminder
{
    static class Program
    {
        static readonly string Message = "看一下远处，活动一下身体";
        static NotifyIcon notify;
        static System.Windows.Forms.Timer timer;

        [STAThread]
        static void Main()
        {
            Application.EnableVisualStyles();

            notify = new NotifyIcon();
            notify.Icon = SystemIcons.Information;
            notify.Visible = true;
            notify.Text = "休息提醒（每小时 00/20/40 分）";

            ContextMenuStrip menu = new ContextMenuStrip();
            menu.Items.Add("立即提醒", null, delegate { ShowReminder(); });
            menu.Items.Add("退出", null, delegate
            {
                notify.Visible = false;
                Application.Exit();
            });
            notify.ContextMenuStrip = menu;
            notify.DoubleClick += delegate { ShowReminder(); };

            timer = new System.Windows.Forms.Timer();
            timer.Tick += delegate
            {
                timer.Stop();
                ShowReminder();
                Arm();
                timer.Start();
            };
            Arm();
            timer.Start();

            notify.BalloonTipTitle = "休息提醒已启动";
            notify.BalloonTipText = "每小时 00/20/40 分提醒。双击托盘图标立即提醒，右键可退出。";
            notify.ShowBalloonTip(5000);

            Application.Run();
            notify.Dispose();
        }

        static void ShowReminder()
        {
            notify.BalloonTipTitle = "该休息一下了";
            notify.BalloonTipText = Message;
            notify.ShowBalloonTip(10000);
        }

        // 对齐到下一个整点时刻：每小时的 00/20/40 分
        static void Arm()
        {
            DateTime now = DateTime.Now;
            DateTime baseTime = now.Date.AddHours(now.Hour);
            DateTime next;
            if (now.Minute < 20) next = baseTime.AddMinutes(20);
            else if (now.Minute < 40) next = baseTime.AddMinutes(40);
            else next = baseTime.AddHours(1);
            timer.Interval = (int)(next - now).TotalMilliseconds + 500;
        }
    }
}
'@

$exe = "$PSScriptRoot\休息提醒.exe"
Add-Type -TypeDefinition $code `
    -ReferencedAssemblies System.Windows.Forms, System.Drawing `
    -OutputAssembly $exe `
    -OutputType WindowsApplication
"Compiled: $exe"

# 开机自启快捷方式，直接指向 exe
$startup = [Environment]::GetFolderPath('Startup')
$lnkPath = Join-Path $startup 'BreakReminder.lnk'
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnkPath)
$sc.TargetPath = $exe
$sc.WorkingDirectory = $PSScriptRoot
$sc.Save()
"Startup shortcut: $lnkPath"
