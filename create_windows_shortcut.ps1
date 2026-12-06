
$ErrorActionPreference = "Stop"

$exe = Join-Path $PSScriptRoot "build\windows\x64\runner\Release\ourbudget.exe"
$shortcutPath = Join-Path $env:APPDATA "Microsoft\Windows\Start Menu\Programs\OurBudget.lnk"

if (-not (Test-Path $exe)) {
    throw "Не найден OurBudget.exe"
}

$source = @'
using System;
using System.Runtime.InteropServices;
using System.Runtime.InteropServices.ComTypes;

[ComImport]
[Guid("00021401-0000-0000-C000-000000000046")]
class ShellLink { }

[ComImport]
[Guid("886D8EEB-8CF2-4446-8D02-CDBA1DBDCF99")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IPropertyStore
{
    void GetCount(out uint count);
    void GetAt(uint index, out PropertyKey key);
    void GetValue(ref PropertyKey key, out PropVariant value);
    void SetValue(ref PropertyKey key, ref PropVariant value);
    void Commit();
}

[StructLayout(LayoutKind.Sequential, Pack = 4)]
struct PropertyKey
{
    public Guid fmtid;
    public uint pid;
}

[StructLayout(LayoutKind.Explicit, Size = 24)]
struct PropVariant
{
    [FieldOffset(0)] public ushort vt;
    [FieldOffset(8)] public IntPtr pointer;
}

public static class ShortcutHelper
{
    [DllImport("ole32.dll")]
    static extern int PropVariantClear(ref PropVariant pvar);

    public static void Create(string exe, string path, string appId)
    {
        var link = (IShellLinkW)new ShellLink();
        link.SetPath(exe);
        link.SetWorkingDirectory(System.IO.Path.GetDirectoryName(exe));

        var store = (IPropertyStore)link;

        var key = new PropertyKey {
            fmtid = new Guid("9F4C2855-9F79-4B39-A8D0-E1D42DE1D5F3"),
            pid = 5
        };

        var value = new PropVariant {
            vt = 31,
            pointer = Marshal.StringToCoTaskMemUni(appId)
        };

        try
        {
            store.SetValue(ref key, ref value);
            store.Commit();

            ((IPersistFile)link).Save(path, true);
        }
        finally
        {
            PropVariantClear(ref value);
        }
    }
}

[ComImport]
[Guid("000214F9-0000-0000-C000-000000000046")]
[InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IShellLinkW
{
    void GetPath();
    void GetIDList();
    void SetIDList();
    void GetDescription();
    void SetDescription();
    void GetWorkingDirectory();
    void SetWorkingDirectory([MarshalAs(UnmanagedType.LPWStr)] string dir);
    void GetArguments();
    void SetArguments();
    void GetHotkey();
    void SetHotkey();
    void GetShowCmd();
    void SetShowCmd();
    void GetIconLocation();
    void SetIconLocation();
    void SetRelativePath();
    void Resolve();
    void SetPath([MarshalAs(UnmanagedType.LPWStr)] string path);
}
'@

Add-Type -TypeDefinition $source

[ShortcutHelper]::Create(
    $exe,
    $shortcutPath,
    "OurBudget.Desktop.1"
)

Write-Host "Ярлык OurBudget создан с AppUserModelID."
Write-Host $shortcutPath
